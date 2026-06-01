import 'package:finalproject/Landingscreen.dart';
import 'package:flutter/material.dart';

// تعريف وهمي للمتطلبات الخارجية لضمان عمل الكود
void navigateTo(Widget page) {
  print("Navigating to new screen: ${page.toStringShort()}");
  // يجب استخدام Navigator.pushReplacement في تطبيقك الحقيقي
}

class LoginView extends StatelessWidget {
  const LoginView({Key? key}) : super(key: key);
  @override
  Widget build(BuildContext context) {
    return const Scaffold(body: Center(child: Text("Login Screen")));
  }
}
// -------------------------------------------------------------------

class OnBoardingView extends StatefulWidget {
  const OnBoardingView({super.key});

  @override
  State<OnBoardingView> createState() => _OnBoardingViewState();
}

class _OnBoardingViewState extends State<OnBoardingView> {
  // بيانات الصفحات (كما هي)
  final List<_Model> list = [
    _Model(
      title: "Smart Student Assistant",
      desc:
      "Say goodbye to long lectures and last-minute cramming with AI power.",
      image: "logo/3e592853b9b16e3ba3625a58bee4b12708296377.png", // تأكد أن المسار صحيح
    ),
    _Model(
      title: "Customized Study Plans",
      desc:
      "Review 2 hour lectures in10 minutes using our podcasts,videos, and mind maps.",
      image: "logo/bb6a01ee7f303168855bf7a6c159063cbae1577b.png", // تأكد أن المسار صحيح
    ),
    _Model(
      title: "Learn Smarter, Not Harder",
      desc:
      "Ace your exams with our smart quizzes and completequestion bank.",
      image: "logo/202711f7732a1421209599a3441cbcc426145152.png", // تأكد أن المسار صحيح
    ),
  ];

  int currentPage = 0;
  final pageController = PageController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            // --- [ التعديل الأول ] ---
            // الجزء العلوي: PageView يحتوي على الصورة فقط
            // استخدمنا Expanded لتقسيم الشاشة بمرونة بدلاً من ارتفاع ثابت
            Expanded(
              flex: 3, // نعطي مساحة أكبر للصورة
              child: PageView.builder(
                controller: pageController,
                itemCount: list.length,
                onPageChanged: (value) {
                  setState(() {
                    currentPage = value;
                  });
                },
                itemBuilder: (context, index) {
                  // هنا نعرض الصورة فقط داخل الـ PageView
                  return Padding(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 32, vertical: 16),
                    child: Image.asset(
                      list[index].image,
                      fit: BoxFit.contain,
                    ),
                  );
                },
              ),
            ),

            // --- [ التعديل الثاني ] ---
            // الجزء السفلي: يحتوي على (العنوان، الوصف، النقاط، الأزرار)
            Expanded(
              flex: 2, // نعطي مساحة أقل للجزء السفلي
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Column(
                  children: [
                    // تم نقل العنوان والوصف إلى هنا
                    // ويتم تحديثهما بناءً على 'currentPage'
                    Text(
                      list[currentPage].title,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                        color: Colors.black,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      list[currentPage].desc,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 18,
                        color: Colors.grey,
                        height: 1.5,
                      ),
                    ),
                    const SizedBox(height: 32), // مسافة بين النص والنقاط

                    // مؤشر الصفحات (النقاط) - كما هو ولكن أصبح تحت النصوص
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: List.generate(
                        list.length,
                            (index) => buildDot(index, currentPage),
                      ),
                    ),

                    const Spacer(), // لدفع الأزرار إلى الأسفل

                    // الأزرار (Skip و Next) - كما هي
                    Row(
                      children: [
                        // زر Skip
                        Expanded(
                          child: OutlinedButton(
                            onPressed: () {
                  // تم إصلاح الخطأ هنا وتوجيه الـ Navigator بشكل صحيح
                  Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => LandingScreen())
              );
            },
                            style: OutlinedButton.styleFrom(
                              padding:
                              const EdgeInsets.symmetric(vertical: 16),
                              side: const BorderSide(color: Colors.blue),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            child: const Text(
                              'Skip',
                              style:
                              TextStyle(fontSize: 18, color: Colors.blue),
                            ),
                          ),
                        ),
                        const SizedBox(width: 16),

                        // زر Next (أو Get Started)
                        Expanded(
                          child: ElevatedButton(
                            onPressed: () {
                              if (currentPage == list.length - 1) {
                                // تم إصلاح الخطأ هنا وتوجيه الـ Navigator بشكل صحيح
                                Navigator.push(
                                    context,
                                    MaterialPageRoute(builder: (context) => LandingScreen())
                                );
                              } else {
                                pageController.nextPage(
                                  duration: const Duration(milliseconds: 300),
                                  curve: Curves.decelerate,
                                );
                              }
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.blue,
                              padding:
                              const EdgeInsets.symmetric(vertical: 16),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                              elevation: 0,
                            ),
                            child: Text(
                              currentPage == list.length - 1
                                  ? 'Get Started'
                                  : 'Next',
                              style: const TextStyle(
                                  fontSize: 18, color: Colors.white),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // دالة مساعدة لبناء النقطة الزرقاء (مؤشر الصفحات) - لم تتغير
  Widget buildDot(int index, int currentPage) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      margin: const EdgeInsets.symmetric(horizontal: 4),
      height: 8,
      width: 8,
      decoration: BoxDecoration(
        color: currentPage == index ? Colors.blue : Colors.blue.withOpacity(0.3),
        borderRadius: BorderRadius.circular(4),
      ),
    );
  }
}

// -------------------------------------------------------------------
// --- [ تم الحذف ] ---
// لم نعد بحاجة لـ OnboardingPageContent
// -------------------------------------------------------------------

// -------------------------------------------------------------------
// كلاس الموديل (كما هو)
class _Model {
  final String image, title, desc;

  _Model({
    required this.title,
    required this.desc,
    required this.image,
  });
}