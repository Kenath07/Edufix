# EduFix Stakeholder Guide

EduFix is the university help desk. A student, lecturer or staff member opens a
ticket. Support staff and lecturers work on it. Admin and management follow the
progress.

App address: **http://localhost:8080**

---

## 1. Demo accounts

Use these accounts to test each role. The password is the same for all six.

| Role | Username | Password | Name |
| --- | --- | --- | --- |
| Student | `testui` | `pass1234` | Test UI |
| Lecturer | `lecturerui` | `pass1234` | Kamala Silva |
| Support staff | `supportui` | `pass1234` | Ruwan Fernando |
| Administrative staff | `adminui` | `pass1234` | Nimal Perera |
| Management | `managementui` | `pass1234` | Anoma Jayawardena |
| System administrator | `sysadminui` | `pass1234` | Sunil Bandara |

`kenath` is a personal student account. Do not use it for a demo.

These are demo accounts. Change the password only on your own copy of the
database. If you change a demo password, the table above becomes wrong.

---

## 2. Sign in

1. Open **http://localhost:8080**.
2. Click **Sign in**, or go to **http://localhost:8080/login**.
3. Type the username. The box turns **green with a tick** when the username
   exists. A yellow note means the username is not in the system. A red box
   means the username is not valid.
4. Type the password and click **Sign in**.
5. The password box turns **green** when the password is correct, then the app
   opens your dashboard. If the password is wrong, both boxes turn **red** and
   you stay on the login page.

Every role lands on the same address, `/dashboard`. The app shows the dashboard
that belongs to your role.

The **sun / moon** button in the top bar switches between light and dark theme.
The theme is remembered in the browser.

---

## 3. Student — `testui`

A student reports a problem and follows it until it is closed.

**Do this:**

1. Sign in as `testui`.
2. The dashboard shows your ticket counts: open, in progress, resolved, closed
   and high priority. It also shows your five newest tickets.
3. Click **New ticket**.
4. Fill in:
   - **Title**: one short line, for example "Cannot open SE2030 course page".
   - **Description**: what happened, where, and what you already tried.
   - **Category**: Academic, Administrative, Technical, Financial, Facility or
     Other.
   - **Priority**: Low, Medium or High.
   - **Attachment**: optional. Add a screenshot or a PDF.
5. Click **Create ticket**. The new ticket page opens.
6. Click **My tickets** to see all your tickets. Use the search box, the status,
   category and priority filters, and the date range. The list shows 10 tickets
   per page.
7. Open a ticket to read the replies from staff and to add your own reply.
8. When the problem is solved, click **Close ticket**. After a ticket is closed,
   you cannot reply to it. Open a new ticket if the problem comes back.

A student can see only their own tickets.

---

## 4. Lecturer — `lecturerui`

A lecturer answers the tickets that admin assigns to them.

**Do this:**

1. Sign in as `lecturerui`.
2. The dashboard shows assigned tickets, pending tickets, tickets resolved this
   week and the average resolution time.
3. Click **Dashboard** or **My tickets** to open the assigned ticket list.
4. Open a ticket to read the full description and the history.
5. Write a reply in the response box and send it. The student can read this
   reply.
6. Change the status when the work moves forward: **In progress**, then
   **Resolved**.
7. A lecturer can open and reply to assigned tickets only. If a ticket is not
   assigned to you, the app sends you to the access denied page.

Admin assigns tickets to lecturers. A lecturer does not assign tickets.

---

## 5. Support staff — `supportui`

Support staff own the queue and close most tickets.

**Do this:**

1. Sign in as `supportui`.
2. Click **Support queue** in the top bar.
3. The page lists two groups:
   - **Assigned to me**: tickets you already own.
   - **Unassigned**: new tickets that no one owns yet.
4. Open a ticket from the unassigned group.
5. Click **Assign to me**, or assign it to another support staff member from the
   list.
6. Read the ticket, then write a reply. The student can read a normal reply.
   Tick **Internal note** when the text is only for staff; the student cannot
   see it.
7. Change the status: **In progress** while you work, **Resolved** when the fix
   is done.
8. The dashboard shows open, in progress, resolved and unassigned counts, plus
   resolved today, high priority count and your average response time.

A support staff member can change the status and reply only on tickets assigned
to them.

---

## 6. Administrative staff — `adminui`

Admin runs the whole help desk: every ticket, every user, and the reply
templates.

**Tickets**

1. Sign in as `adminui`.
2. Click **Support queue** to see all tickets, 10 per page, with the page
   controls at the bottom.
3. Open a ticket to:
   - **Assign** it to a support staff member or a lecturer.
   - **Update the status**.
   - **Add an internal note** for staff only.
4. The dashboard shows all tickets, the newest ten, the status counts and the
   total number of users.

**Users**

1. Click **Users** in the top bar.
2. On this page you can:
   - **Change a role** with the role list, for example make a student a support
     staff member.
   - **Verify** an email address by hand. Do this when the verification email
     did not arrive or mail is not configured. A user cannot sign in before the
     email is verified.
   - **Reset a password**. The app shows a temporary password one time on the
     page. Give it to the user and ask them to change it in **Settings**.
   - **Delete** a user. Delete works only when the user has no tickets. Disable
     the account instead in that case.

**Templates**

1. Open `/admin/templates`.
2. Add a saved reply with a title, a category and the text.
3. Delete a template you no longer need.

---

## 7. Management — `managementui`

Management reads results. This role does not change tickets.

1. Sign in as `managementui`.
2. The dashboard shows ticket counts by status, tickets by category, resolution
   statistics, the resolution rate, the number of active staff and the
   performance of each support staff member.
3. Click **Analytics** for status, category, monthly and staff charts.
4. Open `/management/reports` for ticket, category and resolution trends.
5. To download a report, pick a **from date** and a **to date** in the
   **Download PDF report** box. Then click **Download PDF**. The same box is on
   the reports page.
   - For one month, set the first and the last day of that month.
   - For a shorter period, set any two dates. Both dates count.

The PDF holds six parts: a summary, tickets by status, tickets by category,
tickets by month, staff performance, and a table of every ticket of the chosen
period. It ends with the approval note and the Founder and CEO signature. Every
number is written when you click the button, so the file is always current.

All numbers come from real tickets in the database. There is no sample data in
these figures.

---

## 8. System administrator — `sysadminui`

The system administrator controls accounts.

1. Sign in as `sysadminui`.
2. Click **System admin** in the top bar.
3. The page lists all users with their role and status.
4. Use **Enable / Disable** to block or unblock an account. A disabled user
   cannot sign in.
5. Use the **role list** to move a user to another role.

Use this role with care. A wrong role change gives a user access to other data.

---

## 9. Ticket life cycle

```
Student creates ticket (OPEN)
        |
Admin assigns it, or support takes it
        |
Staff work on it (IN_PROGRESS)
        |
Staff fix it (RESOLVED)
        |
Student confirms and closes it (CLOSED)
```

- **Open**: new, no work started.
- **In progress**: someone is working on it.
- **Resolved**: the fix is done, the student should check it.
- **Closed**: finished. No more replies.

Categories: Academic, Administrative, Technical, Financial, Facility, Other.
Priority: Low, Medium, High.

---

## 10. Every role can do this

- **Dashboard**: your own role dashboard.
- **My profile**: view your account details.
- **Settings**: change your password. Type the current password, then the new
  password twice. The new password needs at least 6 characters.
- **Help**: the FAQ page, open to everyone.
- **Theme button**: light or dark mode.
- **Log out**: use the menu under your name, always log out on a shared
  computer.

**AI ticket helper (guest page)**

The home page has a small **Ask Fixy** button in the bottom right corner. A
guest can tap it and ask any question about tickets. It greets the visitor with
Good morning, Good afternoon or Good evening. It also shows common questions as
buttons. It answers ticket questions only, and says so for any other question.
It does not show any account data.

---

## 11. Common problems

**"Invalid username or password, or your email address is not verified yet."**
The username, the password or the email verification is wrong. Check the
username with the green tick on the login page. Ask admin to verify the email
in **Users**.

**The verification email does not arrive.**
Mail is not configured on this copy of the app. Ask admin to click **Verify** on
the **Users** page.

**Access denied after sign in.**
Your role does not own that page. Use the dashboard link for your role. For
example, only admin sees **Users**, and only sysadmin sees **System admin**.

**A page shows old colours or old layout.**
Hold Shift and click reload, or press Ctrl+F5.

**Login does not work after a code change.**
Restart the app. Java changes need a restart.

---

## 12. Demo script for a presentation (10 minutes)

1. Sign in as `testui`. Show the green username tick and the green password
   state. Create one ticket with a screenshot.
2. Sign out. Sign in as `supportui`. Open **Support queue**, assign the new
   ticket to yourself, add a reply, set it to **In progress**.
3. Sign out. Sign in as `adminui`. Open **Users**, verify a user, then open
   **Response templates**.
4. Sign out. Sign in as `managementui`. Show the analytics and the reports.
5. Sign out. Sign in as `sysadminui`. Show the user list and the enable/disable
   control.
6. Sign back in as `testui`, read the support reply, then close the ticket.
7. Switch the theme once during the demo.
