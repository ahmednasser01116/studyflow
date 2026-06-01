import 'package:flutter/material.dart'; // لو مش موجود

class ApiConstants {
  // الـ Base URL الجديد من الباك اند
  static const String baseUrl = "http://abdelrahman990-001-site1.jtempurl.com/api";

  // الـ Endpoints (نفسها بدون تغيير)
  static const String login = "/Auth/login";
  static const String register = "/Auth/register";

  // لو عندك endpoints تانية (مثل Lectures) أضفها هنا
  static const String myCourses = "/Subjects/my-courses";
  static const String studentDashboard = "/Lectures/student-dashboard";
  static const String uploadLecture = "/Lectures/upload";
  static const String continueStudying = "/Lectures/continue";
}
