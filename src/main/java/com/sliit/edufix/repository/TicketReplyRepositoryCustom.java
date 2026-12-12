package com.sliit.edufix.repository;

import com.sliit.edufix.model.Ticket;
import com.sliit.edufix.model.TicketReply;
import com.sliit.edufix.model.User;

import java.time.LocalDateTime;
import java.util.List;
import java.util.Map;

public interface TicketReplyRepositoryCustom {

    /**
     * Get reply statistics for a user
     * @param user the user to get statistics for
     * @return map containing various statistics
     */
    Map<String, Object> getUserReplyStatistics(User user);

    /**
     * Get average response time for tickets
     * @param startDate the start date for the analysis
     * @param endDate the end date for the analysis
     * @return average response time in minutes
     */
    Double getAverageResponseTime(LocalDateTime startDate, LocalDateTime endDate);

    /**
     * Find tickets with no replies within a time period
     * @param hours the number of hours to check
     * @return list of tickets with no replies
     */
    List<Ticket> findTicketsWithNoRepliesWithinHours(int hours);

    /**
     * Get busiest response times (when most replies are sent)
     * @param days the number of days to analyze
     * @return map of hour to reply count
     */
    Map<Integer, Long> getBusiestResponseTimes(int days);
}