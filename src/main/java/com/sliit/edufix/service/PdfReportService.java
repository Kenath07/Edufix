package com.sliit.edufix.service;

// PDF report service: management report with coloured header and signature.

import com.lowagie.text.Document;
import com.lowagie.text.DocumentException;
import com.lowagie.text.Element;
import com.lowagie.text.Font;
import com.lowagie.text.PageSize;
import com.lowagie.text.Paragraph;
import com.lowagie.text.Phrase;
import com.lowagie.text.Rectangle;
import com.lowagie.text.pdf.BaseFont;
import com.lowagie.text.pdf.ColumnText;
import com.lowagie.text.pdf.PdfContentByte;
import com.lowagie.text.pdf.PdfPCell;
import com.lowagie.text.pdf.PdfPTable;
import com.lowagie.text.pdf.PdfPageEventHelper;
import com.lowagie.text.pdf.PdfReader;
import com.lowagie.text.pdf.PdfStamper;
import com.lowagie.text.pdf.PdfWriter;
import com.sliit.edufix.model.Ticket;
import com.sliit.edufix.model.TicketStatus;
import com.sliit.edufix.model.User;
import com.sliit.edufix.model.UserRole;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;

import java.awt.Color;
import java.io.ByteArrayOutputStream;
import java.io.OutputStream;
import java.time.Duration;
import java.time.LocalDate;
import java.time.LocalDateTime;
import java.time.YearMonth;
import java.time.format.DateTimeFormatter;
import java.util.ArrayList;
import java.util.Arrays;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Locale;
import java.util.Map;
import java.util.stream.Collectors;

/**
 * Builds the management report as a PDF file for a chosen date range.
 */
@Service
public class PdfReportService {

    private static final DateTimeFormatter STAMP =
            DateTimeFormatter.ofPattern("d MMM yyyy, HH:mm", Locale.ENGLISH);
    private static final DateTimeFormatter DATE =
            DateTimeFormatter.ofPattern("d MMM yyyy", Locale.ENGLISH);
    private static final DateTimeFormatter LONG_DATE =
            DateTimeFormatter.ofPattern("d MMMM yyyy", Locale.ENGLISH);

    private static final Color INK = new Color(28, 27, 25);
    private static final Color AMBER = new Color(246, 168, 28);
    private static final Color ORANGE = new Color(242, 101, 34);
    private static final Color BLUE = new Color(47, 91, 255);
    private static final Color HEAD_BG = new Color(250, 247, 241);
    private static final Color LINE = new Color(224, 218, 208);
    private static final Color MUTED = new Color(110, 104, 94);
    private static final Color WHITE = Color.WHITE;
    private static final Color PEN = new Color(31, 58, 120);

    private static final Font BODY = new Font(Font.HELVETICA, 9, Font.NORMAL, INK);
    private static final Font BODY_SMALL = new Font(Font.HELVETICA, 8, Font.NORMAL, MUTED);
    private static final Font SECTION = new Font(Font.HELVETICA, 12, Font.BOLD, INK);
    private static final Font CELL = new Font(Font.HELVETICA, 8, Font.NORMAL, INK);
    private static final Font CELL_BOLD = new Font(Font.HELVETICA, 8, Font.BOLD, INK);
    private static final Font FOOT = new Font(Font.HELVETICA, 8, Font.NORMAL, MUTED);

    @Autowired
    private TicketService ticketService;

    @Autowired
    private UserService userService;

    public void writeManagementReport(OutputStream out, LocalDate from, LocalDate to) {
        if (from == null) {
            from = LocalDate.now().withDayOfMonth(1);
        }
        if (to == null) {
            to = LocalDate.now();
        }
        if (from.isAfter(to)) {
            LocalDate swap = from;
            from = to;
            to = swap;
        }

        final String period = from.format(LONG_DATE) + "  -  " + to.format(LONG_DATE);
        final LocalDate start = from;
        final LocalDate end = to;

        List<Ticket> tickets = ticketService.getAllTickets().stream()
                .filter(t -> t.getCreatedAt() != null)
                .filter(t -> !t.getCreatedAt().toLocalDate().isBefore(start))
                .filter(t -> !t.getCreatedAt().toLocalDate().isAfter(end))
                .collect(Collectors.toList());

        ByteArrayOutputStream buffer = new ByteArrayOutputStream();
        Document document = new Document(PageSize.A4, 36, 36, 108, 150);
        try {
            PdfWriter writer = PdfWriter.getInstance(document, buffer);
            writer.setPageEvent(new HeaderFooterEvent(period));
            document.open();

            addSummary(document, tickets, start, end);
            addStatusTable(document, tickets);
            addCategoryTable(document, tickets);
            addMonthTable(document, tickets, start, end);

            document.add(sectionTitle("Staff performance"));
            document.add(staffTable(tickets));

            document.add(sectionTitle("All tickets in this period"));
            document.add(ticketTable(tickets));

            document.close();

            stampSignature(buffer.toByteArray(), out, end);
        } catch (DocumentException e) {
            throw new IllegalStateException("Could not build the management report", e);
        }
    }

    /**
     * Stamps the approval block and the Founder and CEO signature on the last page.
     */
    private void stampSignature(byte[] pdfBytes, OutputStream out, LocalDate reportDate) {
        try {
            PdfReader reader = new PdfReader(pdfBytes);
            PdfStamper stamper = new PdfStamper(reader, out);
            PdfContentByte canvas = stamper.getOverContent(reader.getNumberOfPages());
            Rectangle page = reader.getPageSizeWithRotation(reader.getNumberOfPages());

            float right = page.getWidth() - 36f;

            BaseFont italic = BaseFont.createFont(BaseFont.TIMES_ITALIC, BaseFont.WINANSI,
                    BaseFont.NOT_EMBEDDED);
            BaseFont regular = BaseFont.createFont(BaseFont.HELVETICA, BaseFont.WINANSI,
                    BaseFont.NOT_EMBEDDED);
            BaseFont bold = BaseFont.createFont(BaseFont.HELVETICA_BOLD, BaseFont.WINANSI,
                    BaseFont.NOT_EMBEDDED);

            // Signature line
            canvas.setLineWidth(0.8f);
            canvas.setColorStroke(LINE);
            canvas.moveTo(right - 200f, 104f);
            canvas.lineTo(right, 104f);
            canvas.stroke();

            // Hand-written style signature above the line
            canvas.setColorFill(PEN);
            canvas.beginText();
            canvas.setFontAndSize(italic, 22f);
            canvas.setTextMatrix(right - 150f, 112f);
            canvas.showText("EduFix");
            canvas.endText();

            canvas.setColorFill(INK);
            canvas.beginText();
            canvas.setFontAndSize(bold, 9f);
            canvas.setTextMatrix(right - 200f, 88f);
            canvas.showText("EduFix Founder and CEO");
            canvas.endText();

            canvas.setColorFill(MUTED);
            canvas.beginText();
            canvas.setFontAndSize(regular, 8f);
            canvas.setTextMatrix(right - 200f, 77f);
            canvas.showText("Date: " + reportDate.format(LONG_DATE));
            canvas.endText();

            // Approval note on the left side of the same band
            canvas.setColorFill(MUTED);
            canvas.beginText();
            canvas.setFontAndSize(regular, 8f);
            canvas.setTextMatrix(36f, 88f);
            canvas.showText("Approved for management use.");
            canvas.setTextMatrix(36f, 77f);
            canvas.showText("Generated from live ticket data on "
                    + LocalDateTime.now().format(STAMP) + ".");
            canvas.endText();

            stamper.close();
            reader.close();
        } catch (Exception e) {
            throw new IllegalStateException("Could not add the signature to the report", e);
        }
    }

    private void addSummary(Document document, List<Ticket> tickets, LocalDate from, LocalDate to)
            throws DocumentException {
        document.add(sectionTitle("Summary"));

        long total = tickets.size();
        long resolved = countStatus(tickets, TicketStatus.RESOLVED);
        long closed = countStatus(tickets, TicketStatus.CLOSED);
        long open = countStatus(tickets, TicketStatus.OPEN);
        long inProgress = countStatus(tickets, TicketStatus.IN_PROGRESS);

        long resolutionRate = total == 0 ? 0 : Math.round(((resolved + closed) * 100.0) / total);
        double avgHours = averageResolutionHours(tickets);
        long staffCount = tickets.stream()
                .filter(t -> t.getAssignedTo() != null)
                .map(t -> t.getAssignedTo().getId())
                .distinct()
                .count();

        PdfPTable table = new PdfPTable(3);
        table.setWidthPercentage(100);
        table.setSpacingAfter(12f);
        addBox(table, "Total tickets", String.valueOf(total));
        addBox(table, "Open and in progress", String.valueOf(open + inProgress));
        addBox(table, "Resolved and closed", String.valueOf(resolved + closed));
        addBox(table, "Resolution rate", resolutionRate + "%");
        addBox(table, "Average resolution time", avgHours + " h");
        addBox(table, "Staff with tickets", String.valueOf(staffCount));
        document.add(table);
    }

    private void addBox(PdfPTable table, String label, String value) {
        PdfPCell cell = new PdfPCell();
        cell.setPadding(9f);
        cell.setBorderColor(LINE);
        cell.setBackgroundColor(HEAD_BG);
        cell.addElement(new Paragraph(label, new Font(Font.HELVETICA, 8, Font.NORMAL, MUTED)));
        cell.addElement(new Paragraph(value, new Font(Font.HELVETICA, 15, Font.BOLD, INK)));
        table.addCell(cell);
    }

    private void addStatusTable(Document document, List<Ticket> tickets) throws DocumentException {
        document.add(sectionTitle("Tickets by status"));
        Map<String, String> rows = new LinkedHashMap<>();
        rows.put("Open", String.valueOf(countStatus(tickets, TicketStatus.OPEN)));
        rows.put("In progress", String.valueOf(countStatus(tickets, TicketStatus.IN_PROGRESS)));
        rows.put("Resolved", String.valueOf(countStatus(tickets, TicketStatus.RESOLVED)));
        rows.put("Closed", String.valueOf(countStatus(tickets, TicketStatus.CLOSED)));
        document.add(twoColumnTable("Status", "Tickets", rows, 45, 55));
    }

    private void addCategoryTable(Document document, List<Ticket> tickets) throws DocumentException {
        document.add(sectionTitle("Tickets by category"));
        Map<String, Long> counts = new LinkedHashMap<>();
        for (Ticket ticket : tickets) {
            String key = ticket.getCategory() == null ? "Unknown" : ticket.getCategory().getLabel();
            counts.merge(key, 1L, Long::sum);
        }
        Map<String, String> rows = new LinkedHashMap<>();
        for (Map.Entry<String, Long> entry : counts.entrySet()) {
            long pct = tickets.isEmpty() ? 0 : Math.round((entry.getValue() * 100.0) / tickets.size());
            rows.put(entry.getKey(), entry.getValue() + "  (" + pct + "%)");
        }
        if (rows.isEmpty()) {
            rows.put("No tickets in this period", "-");
        }
        document.add(twoColumnTable("Category", "Tickets", rows, 70, 30));
    }

    private void addMonthTable(Document document, List<Ticket> tickets, LocalDate from, LocalDate to)
            throws DocumentException {
        document.add(sectionTitle("Tickets by month"));

        Map<String, String> rows = new LinkedHashMap<>();
        DateTimeFormatter monthFormat = DateTimeFormatter.ofPattern("MMM yyyy", Locale.ENGLISH);
        YearMonth cursor = YearMonth.from(from);
        YearMonth last = YearMonth.from(to);
        int guard = 0;
        while (!cursor.isAfter(last) && guard++ < 36) {
            final YearMonth month = cursor;
            long count = tickets.stream()
                    .filter(t -> YearMonth.from(t.getCreatedAt()).equals(month))
                    .count();
            rows.put(cursor.format(monthFormat), String.valueOf(count));
            cursor = cursor.plusMonths(1);
        }
        document.add(twoColumnTable("Month", "Tickets", rows, 70, 30));
    }

    private PdfPTable staffTable(List<Ticket> tickets) throws DocumentException {
        PdfPTable table = new PdfPTable(5);
        table.setWidthPercentage(100);
        table.setWidths(new float[]{34, 16, 14, 18, 18});
        table.setSpacingAfter(12f);
        table.addCell(headerCell("Staff member"));
        table.addCell(headerCell("Assigned"));
        table.addCell(headerCell("Resolved"));
        table.addCell(headerCell("Average time"));
        table.addCell(headerCell("Resolution rate"));
        table.setHeaderRows(1);

        List<User> staffMembers = userService.findByRoles(Arrays.asList(
                UserRole.SUPPORT_STAFF, UserRole.LECTURER, UserRole.ADMINISTRATIVE_STAFF));

        boolean any = false;
        for (User staff : staffMembers) {
            List<Ticket> assigned = tickets.stream()
                    .filter(t -> t.getAssignedTo() != null && staff.getId().equals(t.getAssignedTo().getId()))
                    .collect(Collectors.toList());
            if (assigned.isEmpty()) {
                continue;
            }
            any = true;
            long resolved = assigned.stream()
                    .filter(t -> t.getStatus() == TicketStatus.RESOLVED || t.getStatus() == TicketStatus.CLOSED)
                    .count();
            long rate = Math.round((resolved * 100.0) / assigned.size());
            table.addCell(bodyCell(safe(staff.getFullName()), false));
            table.addCell(bodyCell(String.valueOf(assigned.size()), false));
            table.addCell(bodyCell(String.valueOf(resolved), false));
            table.addCell(bodyCell(averageResolutionHours(assigned) + " h", false));
            table.addCell(bodyCell(rate + "%", false));
        }
        if (!any) {
            emptyRow(table, 5, "No staff had tickets in this period.");
        }
        return table;
    }

    private PdfPTable ticketTable(List<Ticket> tickets) throws DocumentException {
        PdfPTable table = new PdfPTable(7);
        table.setWidthPercentage(100);
        table.setWidths(new float[]{7, 31, 15, 10, 13, 13, 11});
        table.setSpacingAfter(10f);
        table.addCell(headerCell("#"));
        table.addCell(headerCell("Title"));
        table.addCell(headerCell("Category"));
        table.addCell(headerCell("Priority"));
        table.addCell(headerCell("Status"));
        table.addCell(headerCell("Assigned to"));
        table.addCell(headerCell("Created"));
        table.setHeaderRows(1);

        if (tickets.isEmpty()) {
            emptyRow(table, 7, "No tickets in this period.");
        }
        for (Ticket ticket : tickets) {
            table.addCell(bodyCell(String.valueOf(ticket.getId()), false));
            table.addCell(bodyCell(safe(ticket.getTitle()), false));
            table.addCell(bodyCell(ticket.getCategory() == null ? "-" : ticket.getCategory().getLabel(), false));
            table.addCell(bodyCell(ticket.getPriority() == null ? "-" : ticket.getPriority().getLabel(), false));
            table.addCell(bodyCell(ticket.getStatus() == null ? "-" : ticket.getStatus().getLabel(), false));
            table.addCell(bodyCell(assignedName(ticket), false));
            table.addCell(bodyCell(ticket.getCreatedAt() == null ? "-" : ticket.getCreatedAt().format(DATE), false));
        }
        return table;
    }

    private Paragraph sectionTitle(String text) {
        Paragraph paragraph = new Paragraph(text, SECTION);
        paragraph.setSpacingBefore(8f);
        paragraph.setSpacingAfter(6f);
        return paragraph;
    }

    private PdfPTable twoColumnTable(String first, String second,
                                     Map<String, String> rows, float firstWidth, float secondWidth)
            throws DocumentException {
        PdfPTable table = new PdfPTable(2);
        table.setWidthPercentage(100);
        table.setWidths(new float[]{firstWidth, secondWidth});
        table.setSpacingAfter(10f);
        table.addCell(headerCell(first));
        table.addCell(headerCell(second));
        table.setHeaderRows(1);
        for (Map.Entry<String, String> row : rows.entrySet()) {
            table.addCell(bodyCell(row.getKey(), false));
            table.addCell(bodyCell(row.getValue(), false));
        }
        return table;
    }

    private void emptyRow(PdfPTable table, int columns, String text) {
        PdfPCell cell = new PdfPCell(new Phrase(text, CELL));
        cell.setColspan(columns);
        cell.setPadding(6f);
        cell.setBorderColor(LINE);
        table.addCell(cell);
    }

    private PdfPCell headerCell(String text) {
        PdfPCell cell = new PdfPCell(new Phrase(text, CELL_BOLD));
        cell.setPadding(5f);
        cell.setBorderColor(LINE);
        cell.setBackgroundColor(HEAD_BG);
        cell.setHorizontalAlignment(Element.ALIGN_LEFT);
        return cell;
    }

    private PdfPCell bodyCell(String text, boolean bold) {
        PdfPCell cell = new PdfPCell(new Phrase(safe(text), bold ? CELL_BOLD : CELL));
        cell.setPadding(4f);
        cell.setBorderColor(LINE);
        return cell;
    }

    private long countStatus(List<Ticket> tickets, TicketStatus status) {
        return tickets.stream().filter(t -> t.getStatus() == status).count();
    }

    private double averageResolutionHours(List<Ticket> tickets) {
        List<Ticket> resolved = new ArrayList<>();
        for (Ticket ticket : tickets) {
            if (ticket.getResolvedAt() != null && ticket.getCreatedAt() != null) {
                resolved.add(ticket);
            }
        }
        if (resolved.isEmpty()) {
            return 0.0;
        }
        double avgMinutes = resolved.stream()
                .mapToLong(t -> Math.max(0, Duration.between(t.getCreatedAt(), t.getResolvedAt()).toMinutes()))
                .average()
                .orElse(0.0);
        return Math.round((avgMinutes / 60.0) * 10.0) / 10.0;
    }

    private String assignedName(Ticket ticket) {
        if (ticket.getAssignedTo() == null) {
            return "Unassigned";
        }
        return safe(ticket.getAssignedTo().getFullName());
    }

    private String safe(String value) {
        if (value == null || value.trim().isEmpty()) {
            return "-";
        }
        return value;
    }

    /**
     * Draws the coloured header band and the page footer on every page.
     */
    private static class HeaderFooterEvent extends PdfPageEventHelper {

        private final String period;

        HeaderFooterEvent(String period) {
            this.period = period;
        }

        @Override
        public void onEndPage(PdfWriter writer, Document document) {
            Rectangle page = document.getPageSize();
            float width = page.getWidth();
            float height = page.getHeight();
            PdfContentByte canvas = writer.getDirectContent();

            // Colour band: amber body with an orange stripe and a blue accent line
            canvas.setColorFill(AMBER);
            canvas.rectangle(0, height - 74, width, 74);
            canvas.fill();

            canvas.setColorFill(ORANGE);
            canvas.rectangle(0, height - 82, width, 8);
            canvas.fill();

            canvas.setColorFill(BLUE);
            canvas.rectangle(0, height - 85, width, 3);
            canvas.fill();

            Font brand = new Font(Font.HELVETICA, 24, Font.BOLD, WHITE);
            ColumnText.showTextAligned(canvas, Element.ALIGN_LEFT,
                    new Phrase("EduFix", brand), 36, height - 44, 0);

            Font brandSub = new Font(Font.HELVETICA, 9, Font.NORMAL, WHITE);
            ColumnText.showTextAligned(canvas, Element.ALIGN_LEFT,
                    new Phrase("Management report", brandSub), 36, height - 61, 0);

            Font rightSmall = new Font(Font.HELVETICA, 8, Font.NORMAL, WHITE);
            Font rightStrong = new Font(Font.HELVETICA, 9, Font.BOLD, WHITE);
            ColumnText.showTextAligned(canvas, Element.ALIGN_RIGHT,
                    new Phrase("Ticket period", rightSmall), width - 36, height - 36, 0);
            ColumnText.showTextAligned(canvas, Element.ALIGN_RIGHT,
                    new Phrase(period, rightStrong), width - 36, height - 52, 0);
            ColumnText.showTextAligned(canvas, Element.ALIGN_RIGHT,
                    new Phrase("Generated " + LocalDateTime.now().format(STAMP), rightSmall),
                    width - 36, height - 66, 0);

            Phrase footer = new Phrase("EduFix management report  |  page " + writer.getPageNumber(), FOOT);
            ColumnText.showTextAligned(canvas, Element.ALIGN_CENTER, footer,
                    (document.left() + document.right()) / 2, 26, 0);
        }
    }
}
