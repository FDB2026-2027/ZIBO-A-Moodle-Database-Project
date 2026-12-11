/*
 * Foundations of Databases A.Y. 2026-2027 - Homework 3
 * Group ZIBO - "A Moodle Database"
 *
 * JDBC implementation of two principal queries:
 *  - Query 1: students of a course who did not submit an assignment
 *             whose deadline has passed (NOT EXISTS);
 *  - Query 4: participants per course and role.
 *
 * Compile: javac ZiboQueries.java
 * Run:     java -cp .:mysql-connector-j-8.4.0.jar ZiboQueries FDB-101
 *          (on Windows use ; instead of : in the class path)
 *
 * The connection parameters can be changed without recompiling:
 *   java -Ddb.url=jdbc:mysql://localhost:3306/zibo_moodle
 *        -Ddb.user=root -Ddb.password=secret ...
 */

import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Statement;

/**
 * Reads data from the zibo_moodle database and prints the results of
 * two principal queries on screen.
 *
 * @author Group ZIBO
 * @version 1.00
 */
public class ZiboQueries {

    /** The JDBC driver to be used. */
    private static final String DRIVER =
            System.getProperty("db.driver", "com.mysql.cj.jdbc.Driver");

    /** The URL of the database to be accessed. */
    private static final String DATABASE =
            System.getProperty("db.url", "jdbc:mysql://localhost:3306/zibo_moodle");

    /** The username for accessing the database. */
    private static final String USER = System.getProperty("db.user", "root");

    /** The password for accessing the database. */
    private static final String PASSWORD = System.getProperty("db.password", "");

    /**
     * Query 1. The course code is a parameter (?): using a
     * PreparedStatement the value is never concatenated to the SQL
     * text, which also prevents SQL injection.
     */
    private static final String SQL_MISSING =
            "SELECT a.title AS assignment, DATE_FORMAT(a.due_at, '%Y-%m-%d %H:%i') AS due_at, "
          + "       CONCAT(u.first_name, ' ', u.last_name) AS student, u.email "
          + "FROM assignments a "
          + "JOIN courses c     ON c.course_id = a.course_id "
          + "JOIN enrollments e ON e.course_id = a.course_id AND e.role = 'STUDENT' "
          + "JOIN users u       ON u.user_id = e.user_id "
          + "WHERE c.code = ? "
          + "  AND a.due_at < NOW() "
          + "  AND NOT EXISTS (SELECT 1 FROM submissions s "
          + "                  WHERE s.assignment_id = a.assignment_id "
          + "                    AND s.user_id = e.user_id) "
          + "ORDER BY a.due_at, student";

    /** Query 4: no parameter, a plain Statement is enough. */
    private static final String SQL_PARTICIPANTS =
            "SELECT c.code, c.title, "
          + "       COUNT(CASE WHEN e.role = 'TEACHER' THEN 1 END) AS teachers, "
          + "       COUNT(CASE WHEN e.role = 'STUDENT' THEN 1 END) AS students "
          + "FROM courses c "
          + "LEFT JOIN enrollments e ON e.course_id = c.course_id "
          + "GROUP BY c.course_id, c.code, c.title "
          + "ORDER BY c.code";

    /**
     * Runs the two queries.
     *
     * @param args the course code for Query 1 (default FDB-101).
     */
    public static void main(String[] args) {

        final String courseCode = (args.length > 0) ? args[0] : "FDB-101";

        // start and end time of each step
        long start;
        long end;

        try {
            // register the JDBC driver
            Class.forName(DRIVER);
            System.out.printf("Driver %s successfully registered.%n", DRIVER);
        } catch (ClassNotFoundException e) {
            System.out.printf("Driver %s not found: %s.%n", DRIVER, e.getMessage());
            System.exit(-1);
        }

        // try-with-resources: the connection, the statements and the
        // result sets are closed automatically, also after an error
        start = System.currentTimeMillis();
        try (Connection con = DriverManager.getConnection(DATABASE, USER, PASSWORD)) {
            end = System.currentTimeMillis();
            System.out.printf("Connection to %s established in %,d ms.%n%n",
                    DATABASE, end - start);

            // ---------------- Query 1 ----------------
            try (PreparedStatement pstmt = con.prepareStatement(SQL_MISSING)) {
                pstmt.setString(1, courseCode);

                start = System.currentTimeMillis();
                try (ResultSet rs = pstmt.executeQuery()) {
                    end = System.currentTimeMillis();
                    System.out.printf("Query 1 executed in %,d ms.%n", end - start);
                    System.out.printf("Missing submissions in course %s:%n", courseCode);

                    int rows = 0;
                    while (rs.next()) {
                        rows++;
                        System.out.printf("- %-26s due %s  %-15s %s%n",
                                rs.getString("assignment"),
                                rs.getString("due_at"),
                                rs.getString("student"),
                                rs.getString("email"));
                    }
                    if (rows == 0) {
                        System.out.printf("- none: every student submitted.%n");
                    }
                }
            }

            System.out.println();

            // ---------------- Query 4 ----------------
            try (Statement stmt = con.createStatement()) {
                start = System.currentTimeMillis();
                try (ResultSet rs = stmt.executeQuery(SQL_PARTICIPANTS)) {
                    end = System.currentTimeMillis();
                    System.out.printf("Query 4 executed in %,d ms.%n", end - start);
                    System.out.printf("%-8s %-27s %8s %8s%n",
                            "Course", "Title", "Teachers", "Students");
                    while (rs.next()) {
                        System.out.printf("%-8s %-27s %8d %8d%n",
                                rs.getString("code"),
                                rs.getString("title"),
                                rs.getInt("teachers"),
                                rs.getInt("students"));
                    }
                }
            }

        } catch (SQLException e) {
            System.out.printf("Database access error:%n");
            // cycle in the exception chain
            while (e != null) {
                System.out.printf("- Message: %s%n", e.getMessage());
                System.out.printf("- SQL status code: %s%n", e.getSQLState());
                System.out.printf("- SQL error code: %s%n%n", e.getErrorCode());
                e = e.getNextException();
            }
        }

        System.out.printf("%nResources released. Program end.%n");
    }
}
