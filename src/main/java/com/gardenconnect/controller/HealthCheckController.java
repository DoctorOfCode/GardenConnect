package com.gardenconnect.controller;

import com.gardenconnect.concurrency.AsyncActivityProcessor;
import com.gardenconnect.config.DatabaseConfig;
import com.gardenconnect.listener.SessionListener;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;

import java.io.IOException;
import java.io.PrintWriter;
import java.time.Instant;

/**
 * Lightweight health-check servlet exposing runtime connectivity and telemetry
 * status as JSON at {@code GET /health}.
 *
 * <p>Verifies HikariCP MySQL database connectivity via {@link DatabaseConfig#isHealthy()},
 * reports active HTTP session count from {@link SessionListener#getActiveSessionsCount()},
 * and surfaces asynchronous audit-logger queue metrics from {@link AsyncActivityProcessor}.</p>
 */
@WebServlet(name = "HealthCheckController", urlPatterns = {"/health"})
public class HealthCheckController extends HttpServlet {

    private static final long serialVersionUID = 1L;
    private static final Logger logger = LoggerFactory.getLogger(HealthCheckController.class);

    /**
     * Handles HTTP GET requests and returns a JSON health payload.
     * Returns HTTP 200 when the database pool is healthy, or HTTP 503 otherwise.
     */
    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        response.setContentType("application/json;charset=UTF-8");
        response.setHeader("Cache-Control", "no-store, no-cache, must-revalidate");

        boolean dbHealthy = false;
        try {
            dbHealthy = DatabaseConfig.isHealthy();
        } catch (Exception e) {
            logger.warn("Health check database probe threw an exception: {}", e.getMessage());
        }

        int activeSessions = SessionListener.getActiveSessionsCount();
        AsyncActivityProcessor asyncProcessor = AsyncActivityProcessor.getInstance();
        int enqueuedLogs = asyncProcessor.getTotalEnqueued();
        int persistedLogs = asyncProcessor.getTotalPersisted();
        int queueDepth = asyncProcessor.getQueueSize();

        response.setStatus(dbHealthy ? HttpServletResponse.SC_OK : HttpServletResponse.SC_SERVICE_UNAVAILABLE);

        try (PrintWriter out = response.getWriter()) {
            out.printf(
                    "{\"status\":\"%s\",\"database\":\"%s\",\"activeSessions\":%d,\"auditLogs\":{\"enqueued\":%d,\"persisted\":%d,\"queued\":%d},\"timestamp\":\"%s\"}",
                    dbHealthy ? "UP" : "DEGRADED",
                    dbHealthy ? "CONNECTED" : "UNAVAILABLE",
                    activeSessions,
                    enqueuedLogs,
                    persistedLogs,
                    queueDepth,
                    Instant.now().toString()
            );
        }
    }
}
