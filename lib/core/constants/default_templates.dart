import '../../models/subject_template.dart';
import 'app_constants.dart';

class DefaultTemplates {
  static List<SubjectTemplate> templates() {
    return [
      SubjectTemplate(
        id: 'tpl_cs',
        name: AppConstants.defaultProgramCs,
        builtIn: true,
        subjects: const [
          TemplateSubject(
            id: 'cs_1',
            title: 'Programming Fundamentals',
            creditHours: 3,
            includeInGpa: true,
            tag: 'Core',
          ),
          TemplateSubject(
            id: 'cs_2',
            title: 'Programming Fundamentals Lab',
            creditHours: 1,
            includeInGpa: true,
            tag: 'Core',
          ),
          TemplateSubject(
            id: 'cs_3',
            title: 'Calculus and Analytical Geometry',
            creditHours: 3,
            includeInGpa: true,
            tag: 'Core',
          ),
          TemplateSubject(
            id: 'cs_4',
            title: 'English Composition',
            creditHours: 3,
            includeInGpa: true,
            tag: 'General',
          ),
          TemplateSubject(
            id: 'cs_5',
            title: 'Islamic Studies / Ethics',
            creditHours: 2,
            includeInGpa: true,
            tag: 'General',
          ),
          TemplateSubject(
            id: 'cs_6',
            title: 'Introduction to Information Technology',
            creditHours: 3,
            includeInGpa: true,
            tag: 'Core',
          ),
        ],
      ),
      SubjectTemplate(
        id: 'tpl_eng',
        name: AppConstants.defaultProgramEnglish,
        builtIn: true,
        subjects: const [
          TemplateSubject(
            id: 'eng_1',
            title: 'Introduction to Literature',
            creditHours: 3,
            includeInGpa: true,
            tag: 'Core',
          ),
          TemplateSubject(
            id: 'eng_2',
            title: 'English Grammar and Composition',
            creditHours: 3,
            includeInGpa: true,
            tag: 'Core',
          ),
          TemplateSubject(
            id: 'eng_3',
            title: 'Communication Skills',
            creditHours: 3,
            includeInGpa: true,
            tag: 'General',
          ),
          TemplateSubject(
            id: 'eng_4',
            title: 'Pakistan Studies',
            creditHours: 2,
            includeInGpa: true,
            tag: 'General',
          ),
          TemplateSubject(
            id: 'eng_5',
            title: 'Academic Reading',
            creditHours: 3,
            includeInGpa: true,
            tag: 'Core',
          ),
          TemplateSubject(
            id: 'eng_6',
            title: 'Introduction to Linguistics',
            creditHours: 3,
            includeInGpa: true,
            tag: 'Core',
          ),
        ],
      ),
      const SubjectTemplate(
        id: 'tpl_custom',
        name: 'Custom Template',
        builtIn: true,
        subjects: [],
      ),
    ];
  }
}

