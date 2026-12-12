package com.sliit.edufix.controller;

// Management controller: analytics and signed PDF report.

import com.sliit.edufix.model.User;
import com.sliit.edufix.service.DashboardService;
import com.sliit.edufix.service.PdfReportService;
import com.sliit.edufix.service.TicketService;
import com.sliit.edufix.service.UserService;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.http.HttpHeaders;
import org.springframework.http.MediaType;
import org.springframework.security.core.Authentication;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;

import javax.servlet.http.HttpServletResponse;
import java.io.OutputStream;
import java.time.LocalDate;
import java.util.List;
import java.util.Map;

@Controller
@RequestMapping("/management")
public class ManagementController {

    @Autowired
    private TicketService ticketService;

    @Autowired
    private UserService userService;

    @Autowired
    private DashboardService dashboardService;

    @Autowired
    private PdfReportService pdfReportService;

    @GetMapping("/dashboard")
    public String showDashboard(Authentication authentication, Model model) {
        if (authentication == null) {
            return "redirect:/login";
        }
        User currentUser = userService.findByUsername(authentication.getName());
        if (currentUser == null) {
            return "redirect:/login";
        }

        model.addAttribute("currentUser", currentUser);
        dashboardService.populateManagementDashboard(model);
        model.addAttribute("reportFrom", LocalDate.now().withDayOfMonth(1).toString());
        model.addAttribute("reportTo", LocalDate.now().toString());

        return "dashboard/management";
    }

    @GetMapping("/analytics")
    public String showAnalytics(Authentication authentication, Model model) {
        User currentUser = userService.findByUsername(authentication.getName());
        if (currentUser == null) {
            return "redirect:/login";
        }

        // Detailed analytics
        Map<String, Long> categoryStats = ticketService.getTicketCountByCategory();
        Double resolutionStats = ticketService.getAverageResolutionTime();
        Map<String, Long> monthlyStats = ticketService.getMonthlyTicketCount();
        Map<String, Long> supportPerformance = ticketService.getSupportStaffPerformance();

        Map<String, Long> statusStats = new java.util.LinkedHashMap<>();
        for (com.sliit.edufix.model.TicketStatus status : com.sliit.edufix.model.TicketStatus.values()) {
            statusStats.put(status.getLabel(), ticketService.getTicketCountByStatus(status));
        }

        model.addAttribute("currentUser", currentUser);
        model.addAttribute("statusStats", statusStats);
        model.addAttribute("categoryStats", categoryStats);
        model.addAttribute("resolutionStats", resolutionStats);
        model.addAttribute("monthlyStats", monthlyStats);
        model.addAttribute("supportPerformance", supportPerformance);

        return "management/analytics";
    }

    @GetMapping("/reports")
    public String showReports(Authentication authentication, Model model) {
        User currentUser = userService.findByUsername(authentication.getName());
        if (currentUser == null) {
            return "redirect:/login";
        }

        // Get data for reports
        List<Map<String, Object>> ticketTrends = ticketService.getTicketTrends();
        List<Map<String, Object>> categoryTrends = ticketService.getCategoryTrends();
        List<Map<String, Object>> resolutionTrends = ticketService.getResolutionTrends();

        model.addAttribute("currentUser", currentUser);
        model.addAttribute("reportFrom", LocalDate.now().withDayOfMonth(1).toString());
        model.addAttribute("reportTo", LocalDate.now().toString());
        model.addAttribute("ticketTrends", ticketTrends);
        model.addAttribute("categoryTrends", categoryTrends);
        model.addAttribute("resolutionTrends", resolutionTrends);

        return "management/reports";
    }

    /**
     * Full management report as a downloadable PDF file.
     */
    @GetMapping("/reports/pdf")
    public void downloadReportPdf(Authentication authentication,
                                  @RequestParam(value = "from", required = false) String from,
                                  @RequestParam(value = "to", required = false) String to,
                                  HttpServletResponse response) {
        if (authentication == null) {
            response.setStatus(HttpServletResponse.SC_UNAUTHORIZED);
            return;
        }
        User currentUser = userService.findByUsername(authentication.getName());
        if (currentUser == null) {
            response.setStatus(HttpServletResponse.SC_UNAUTHORIZED);
            return;
        }

        LocalDate fromDate = parseDate(from, LocalDate.now().withDayOfMonth(1));
        LocalDate toDate = parseDate(to, LocalDate.now());
        if (fromDate.isAfter(toDate)) {
            LocalDate swap = fromDate;
            fromDate = toDate;
            toDate = swap;
        }

        String fileName = "edufix-management-report-"
                + fromDate + "-to-" + toDate + ".pdf";
        response.setContentType(MediaType.APPLICATION_PDF_VALUE);
        response.setHeader(HttpHeaders.CONTENT_DISPOSITION,
                "attachment; filename=\"" + fileName + "\"");

        try (OutputStream out = response.getOutputStream()) {
            pdfReportService.writeManagementReport(out, fromDate, toDate);
            out.flush();
        } catch (Exception e) {
            throw new IllegalStateException("Could not create the management report", e);
        }
    }

    private LocalDate parseDate(String value, LocalDate fallback) {
        if (value == null || value.trim().isEmpty()) {
            return fallback;
        }
        try {
            return LocalDate.parse(value.trim());
        } catch (RuntimeException e) {
            return fallback;
        }
    }
}
