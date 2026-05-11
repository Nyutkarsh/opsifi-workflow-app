enum EventStatus {
  NOT_STARTED,
  STARTED,
  PAUSED,
  COMPLETED,
  CANCEL,
  ANALYTICS_DONE
}

enum IssueRadioOption { to_store, head_office }

enum HomeOptions { OVERDUE, ONGOING, COMPLETED, NOT_STARTED, DELAYED, UPCOMING }

enum IssueRadioOptionType { HEAD_OFFICE, TO_STORE }

enum TaskStatus {
  PENDING,
  ONGOING,
  COMPLETED,
  MODIFIED,
  CANCEL,
  NOT_STARTED,
  DELAYED
}

enum IssueStatus { OPEN, RESOLVED, APPROVED, RE_OPENED, IN_PROGRESS }

enum NotificationType { event, notification, issue, task }

enum TaskAssignType { taskAssignUser, task_assign }

enum UserType { manager, supervisor, worker, event_pi_user, staff }

enum TaskType { regular, irregular }

enum LoginType { NORMAL, EVENT_PI_USER }

enum ImageType { png, jpg, jpeg, pdf, doc, txt, pptx }

enum TicketStatus { RAISED, CLOSED }

enum Time { Latest, Old }

enum Alphabetically { atoz, ztoa }

enum TaskPriority { Low, Medium, High, Highest }

enum SurveyType {
  TextBox,
  Textbox,
  CheckBox,
  Checkbox,
  Dropdown,
  Files,
  Radiobutton,
  Radiobuttons,
  FileText,
  TextArea,
  DatePicker,
  TimePicker,
  Timepicker
}

enum UserSubmittedType {
  SUBMITTED,
  PENDING,
}

enum SurveyFormStatus { PENDING, SUBMITTED }

enum SupportFormStatus { PENDING, SUBMITTED, RAISED }

// Business Type Enum
class BusinessTypeOption {
  final String value;
  final String label;

  const BusinessTypeOption({required this.value, required this.label});
}

class BusinessTypes {
  static const List<BusinessTypeOption> options = [
    BusinessTypeOption(value: "RETAIL_CHAIN", label: "Retail Chain"),
    BusinessTypeOption(value: "MANUFACTURING", label: "Manufacturing"),
    BusinessTypeOption(value: "SERVICES", label: "Services"),
    BusinessTypeOption(value: "TECHNOLOGY", label: "Technology"),
    BusinessTypeOption(value: "HEALTHCARE", label: "Healthcare"),
    BusinessTypeOption(value: "EDUCATION", label: "Education"),
    BusinessTypeOption(value: "HOSPITALITY", label: "Hospitality"),
    BusinessTypeOption(value: "FINANCE", label: "Finance"),
    BusinessTypeOption(value: "REAL_ESTATE", label: "Real Estate"),
    BusinessTypeOption(value: "CONSTRUCTION", label: "Construction"),
    BusinessTypeOption(value: "TRANSPORTATION", label: "Transportation"),
    BusinessTypeOption(value: "AGRICULTURE", label: "Agriculture"),
    BusinessTypeOption(value: "ENERGY", label: "Energy"),
    BusinessTypeOption(value: "ENTERTAINMENT", label: "Entertainment"),
    BusinessTypeOption(value: "OTHER", label: "Other"),
  ];
}

// Business SubType Enum
class BusinessSubTypeOption {
  final String value;
  final String label;

  const BusinessSubTypeOption({required this.value, required this.label});
}

class BusinessSubTypes {
  static const List<BusinessSubTypeOption> options = [
    BusinessSubTypeOption(value: "GROCERY", label: "Grocery Store"),
    BusinessSubTypeOption(value: "CLOTHING", label: "Clothing Store"),
    BusinessSubTypeOption(value: "ELECTRONICS", label: "Electronics Store"),
    BusinessSubTypeOption(value: "RESTAURANT", label: "Restaurant"),
    BusinessSubTypeOption(value: "PHARMACY", label: "Pharmacy"),
    BusinessSubTypeOption(value: "BOOKSTORE", label: "Bookstore"),
    BusinessSubTypeOption(value: "AUTOMOTIVE", label: "Automotive"),
    BusinessSubTypeOption(value: "HOME_GOODS", label: "Home Goods"),
    BusinessSubTypeOption(value: "SPORTS", label: "Sports & Recreation"),
    BusinessSubTypeOption(value: "BEAUTY", label: "Beauty & Personal Care"),
    BusinessSubTypeOption(value: "CONSULTING", label: "Consulting"),
    BusinessSubTypeOption(value: "SOFTWARE", label: "Software Development"),
    BusinessSubTypeOption(value: "MARKETING", label: "Marketing & Advertising"),
    BusinessSubTypeOption(value: "ACCOUNTING", label: "Accounting & Finance"),
    BusinessSubTypeOption(value: "LEGAL", label: "Legal Services"),
    BusinessSubTypeOption(value: "SCHOOL", label: "School"),
    BusinessSubTypeOption(value: "INSTITUTE", label: "Institute"),
    BusinessSubTypeOption(value: "OTHER", label: "Other"),
  ];
}

// Country Enum
class CountryOption {
  final String value;
  final String label;

  const CountryOption({required this.value, required this.label});
}

class Countries {
  static const List<CountryOption> options = [
    CountryOption(value: "US", label: "United States"),
    CountryOption(value: "IN", label: "India"),
    CountryOption(value: "CA", label: "Canada"),
    CountryOption(value: "UK", label: "United Kingdom"),
    CountryOption(value: "AU", label: "Australia"),
    CountryOption(value: "DE", label: "Germany"),
    CountryOption(value: "FR", label: "France"),
    CountryOption(value: "JP", label: "Japan"),
    CountryOption(value: "SG", label: "Singapore"),
    CountryOption(value: "AE", label: "United Arab Emirates"),
    CountryOption(value: "BR", label: "Brazil"),
    CountryOption(value: "MX", label: "Mexico"),
    CountryOption(value: "IT", label: "Italy"),
    CountryOption(value: "ES", label: "Spain"),
    CountryOption(value: "NL", label: "Netherlands"),
    CountryOption(value: "CH", label: "Switzerland"),
    CountryOption(value: "SE", label: "Sweden"),
    CountryOption(value: "NO", label: "Norway"),
    CountryOption(value: "DK", label: "Denmark"),
    CountryOption(value: "FI", label: "Finland"),
  ];
}
