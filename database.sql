CREATE DATABASE IF NOT EXISTS helpdesk CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE helpdesk;

CREATE TABLE IF NOT EXISTS faqs (
  id INT AUTO_INCREMENT PRIMARY KEY,
  category VARCHAR(40) NOT NULL,
  question VARCHAR(255) NOT NULL,
  answer TEXT NOT NULL,
  keywords VARCHAR(500) NOT NULL DEFAULT '',
  active TINYINT(1) NOT NULL DEFAULT 1,
  hits INT NOT NULL DEFAULT 0
);

CREATE TABLE IF NOT EXISTS faq_variants (
  id INT AUTO_INCREMENT PRIMARY KEY,
  faq_id INT NOT NULL,
  question VARCHAR(255) NOT NULL,
  FOREIGN KEY (faq_id) REFERENCES faqs(id) ON DELETE CASCADE
);

CREATE TABLE IF NOT EXISTS chat_logs (
  id INT AUTO_INCREMENT PRIMARY KEY,
  message VARCHAR(500) NOT NULL,
  faq_id INT NULL,
  score FLOAT NOT NULL DEFAULT 0,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

INSERT INTO faqs (id, category, question, answer, keywords) VALUES
(1,'Registration','What are the requirements for enrollment?',
'Requirements (confirm with the Registrar''s Office):\n- Accomplished enrollment form\n- Report Card / Form 138 (transferees: Transcript of Records)\n- PSA birth certificate\n- Certificate of Good Moral Character\n- 2x2 ID photos\n\nEnrollment period: announced every term on the school page and academic calendar.\n\nOnline enrollment: open the online enrollment portal, create an account, fill in the form, upload your documents, pay the fees, then wait for the confirmation.',
'enroll enrollment enrol register registration admission requirements documents submit period portal'),
(2,'Academics','When does the semester start and end?',
'First day of classes, semester break and last day are all listed in the official academic calendar. Get it from the Registrar''s Office or the school website, and watch the announcements for any change.',
'semester start end classes break calendar schedule term academic sem'),
(3,'Academics','How can I check my grades?',
'View grades in the student portal under "Grades" after logging in. Grades are released after the faculty submits them, usually near the end of each term. For a correction, fill out a grade correction request with your instructor''s signature and submit it to the Registrar''s Office.',
'grades grade check view portal release correction results gwa'),
(4,'Financial','Are there scholarships or financial assistance programs?',
'Yes, the school offers scholarships and financial assistance. Eligibility usually depends on grades, financial need or special talents. Typical requirements: application form, copy of grades, proof of income, recommendation letter. Ask the Scholarship / Student Affairs Office for the list of available programs and deadlines.',
'scholarship scholarships financial assistance aid grant discount eligible apply'),
(5,'Payments','How much are the tuition and other school fees?',
'Tuition and miscellaneous fees (library, laboratory, ID, registration, etc.) vary by program and are posted by the Cashier / Accounting Office each term. Tuition is free only if you qualify under a government or school program. Payment methods: cash at the Cashier, bank deposit, and online payment channels if available.',
'tuition fee fees pay payment cost price miscellaneous free cashier method how much'),
(6,'Registration','How can I request school documents?',
'Go to the Registrar''s Office, fill out the document request form and pay the fee. Certificate of Enrollment: usually same day to a few days. Transcript of Records (TOR): needs a valid ID and clearance, with a longer processing time. Certificate of Good Moral Character: request from the Guidance / Student Affairs Office.',
'document documents certificate enrollment tor transcript records good moral request registrar'),
(7,'Academics','What should I do if I fail a subject?',
'Talk to your adviser first. Failed subjects can be retaken, and the retake is counted in your record. Several failures may affect your academic standing (probation or load limits). You can still graduate once all required subjects are passed, though it may take extra time.',
'fail failed failing subject retake repeat standing probation graduation graduate'),
(8,'Campus','What facilities and services are available on campus?',
'The campus has a library, computer laboratories and study areas. Free Wi-Fi is available in designated areas. Other services may include a clinic, canteen and guidance office. Ask the Student Affairs Office for the campus map and schedules.',
'facilities services campus library wifi wi-fi internet computer laboratory lab study area clinic'),
(9,'Student Life','How can I join student organizations and activities?',
'Visit the Student Affairs / Student Council Office for the list of recognized organizations. To become a member, fill out the membership form during recruitment week and meet the organization''s requirements. The school also holds events such as intramurals, foundation week and seminars. Check the bulletin boards and school page.',
'student organization organizations org club join member membership activities events extracurricular'),
(10,'Support','Who should I contact if I have academic or personal concerns?',
'Academic help: your subject instructor, adviser or program head. Personal concerns: the Guidance and Counseling Office (confidential). Other student concerns: the Student Affairs Office or Student Council.',
'contact concern concerns help guidance counseling counselor adviser personal problem assistance support');

INSERT INTO faq_variants (faq_id, question) VALUES
(1,'What documents do I need to submit?'),(1,'When is the enrollment period?'),(1,'How can I enroll online?'),
(2,'When is the first day of classes?'),(2,'When is the semester break?'),(2,'Where can I find the academic calendar?'),
(3,'Where can I view my grades online?'),(3,'When will grades be released?'),(3,'How can I request a grade correction?'),
(4,'What scholarships are available?'),(4,'Who is eligible to apply?'),(4,'What are the requirements for scholarship?'),
(5,'Is tuition free?'),(5,'Are there miscellaneous fees?'),(5,'What payment methods are accepted?'),
(6,'How do I get my Certificate of Enrollment?'),(6,'How can I request my Transcript of Records (TOR)?'),(6,'Where can I request a Certificate of Good Moral Character?'),
(7,'Can I retake the subject?'),(7,'Will it affect my academic standing?'),(7,'Can I still qualify for graduation?'),
(8,'Is there a university library?'),(8,'Is free Wi-Fi available?'),(8,'Are there computer laboratories and study areas?'),
(9,'What organizations are available?'),(9,'How can I become a member?'),(9,'Are there university events and extracurricular activities?'),
(10,'Where can I ask for academic assistance?'),(10,'Is there a guidance and counseling office?'),(10,'Who should I approach for student concerns?');
