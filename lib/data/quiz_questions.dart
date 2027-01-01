
class QuizQuestion {
  final String question;
  final List<String> options;
  final int correctAnswer;
  final String explanation;

  const QuizQuestion({
    required this.question,
    required this.options,
    required this.correctAnswer,
    required this.explanation,
  });
}

class QuizQuestionBank {
  static const Map<String, List<QuizQuestion>> questions = {

    // ==========================================
    // CSM3114 - FRAMEWORK BASED MOBILE APPLICATION DEVELOPMENT
    // ==========================================

    'CSM3114': [
      QuizQuestion(
        question: 'What is Flutter primarily used for?',
        options: [
          'Developing mobile applications',
          'Creating database servers',
          'Editing videos',
          'Managing computer networks',
        ],
        correctAnswer: 0,
        explanation: 'Flutter is a UI framework used to build applications for multiple platforms.',
      ),
      QuizQuestion(
        question: 'Which programming language is used by Flutter?',
        options: ['Java', 'Dart', 'Python', 'Kotlin'],
        correctAnswer: 1,
        explanation: 'Flutter uses Dart as its main programming language.',
      ),
      QuizQuestion(
        question: 'What is a Widget in Flutter?',
        options: [
          'A database table',
          'A programming error',
          'A building block of the user interface',
          'A network connection',
        ],
        correctAnswer: 2,
        explanation: 'Widgets are the basic building blocks used to create Flutter user interfaces.',
      ),
      QuizQuestion(
        question: 'Which widget is used to arrange children vertically?',
        options: ['Row', 'Column', 'Stack', 'Container'],
        correctAnswer: 1,
        explanation: 'Column arranges its child widgets vertically.',
      ),
      QuizQuestion(
        question: 'Which widget allows a user to scroll through a list?',
        options: ['ListView', 'Center', 'Padding', 'Icon'],
        correctAnswer: 0,
        explanation: 'ListView displays a scrollable list of widgets.',
      ),
      QuizQuestion(
        question: 'What is the purpose of setState() in Flutter?',
        options: [
          'To delete an application',
          'To update the user interface after a state change',
          'To connect to Firebase',
          'To create a new project',
        ],
        correctAnswer: 1,
        explanation: 'setState() tells Flutter that the widget state has changed and the UI should rebuild.',
      ),
      QuizQuestion(
        question: 'Which Flutter widget is suitable for a screen with changing data?',
        options: ['StatelessWidget', 'StatefulWidget', 'Text', 'Icon'],
        correctAnswer: 1,
        explanation: 'StatefulWidget is used when a widget needs to maintain changing state.',
      ),
      QuizQuestion(
        question: 'What is Provider commonly used for in Flutter?',
        options: [
          'State management',
          'Image editing',
          'Creating animations only',
          'Writing HTML',
        ],
        correctAnswer: 0,
        explanation: 'Provider helps manage and share application state across widgets.',
      ),
      QuizQuestion(
        question: 'Which format is commonly used to exchange data with REST APIs?',
        options: ['MP3', 'JPEG', 'JSON', 'PDF'],
        correctAnswer: 2,
        explanation: 'JSON is a lightweight data format commonly used in API communication.',
      ),
      QuizQuestion(
        question: 'What is the purpose of Navigator.push()?',
        options: [
          'To close the application',
          'To navigate to another screen',
          'To delete stored data',
          'To refresh the internet connection',
        ],
        correctAnswer: 1,
        explanation: 'Navigator.push() adds a new route to the navigation stack.',
      ),
    ],

    // ==========================================
    // CSM3103 - FRONT-END DEVELOPMENT
    // ==========================================

    'CSM3103': [
      QuizQuestion(
        question: 'What is the main purpose of HTML?',
        options: [
          'To structure web page content',
          'To manage databases',
          'To create server connections',
          'To edit images',
        ],
        correctAnswer: 0,
        explanation: 'HTML defines the structure and content of a web page.',
      ),
      QuizQuestion(
        question: 'What does CSS stand for?',
        options: [
          'Computer Style System',
          'Cascading Style Sheets',
          'Creative Software Structure',
          'Central Styling Service',
        ],
        correctAnswer: 1,
        explanation: 'CSS stands for Cascading Style Sheets and controls the appearance of web pages.',
      ),
      QuizQuestion(
        question: 'Which HTML tag is used to create a hyperlink?',
        options: ['<link>', '<p>', '<a>', '<img>'],
        correctAnswer: 2,
        explanation: 'The anchor tag <a> creates hyperlinks to other pages or resources.',
      ),
      QuizQuestion(
        question: 'Which CSS property changes the text colour?',
        options: ['background', 'font-size', 'color', 'margin'],
        correctAnswer: 2,
        explanation: 'The color property controls the colour of text.',
      ),
      QuizQuestion(
        question: 'Which language adds interactivity to web pages?',
        options: ['HTML', 'CSS', 'JavaScript', 'SQL'],
        correctAnswer: 2,
        explanation: 'JavaScript allows web pages to respond to user actions and update dynamically.',
      ),
      QuizQuestion(
        question: 'What does the DOM represent?',
        options: [
          'A database management tool',
          'A programming language',
          'A structured representation of an HTML document',
          'A web hosting service',
        ],
        correctAnswer: 2,
        explanation: 'The Document Object Model represents a web page as a tree of objects.',
      ),
      QuizQuestion(
        question: 'Which CSS layout system is designed for one-dimensional layouts?',
        options: ['Flexbox', 'Database Grid', 'HTML Canvas', 'SQL Layout'],
        correctAnswer: 0,
        explanation: 'Flexbox is designed to arrange items along one dimension: a row or a column.',
      ),
      QuizQuestion(
        question: 'Which HTML attribute provides alternative text for an image?',
        options: ['src', 'href', 'alt', 'class'],
        correctAnswer: 2,
        explanation: 'The alt attribute provides alternative text for images, improving accessibility.',
      ),
      QuizQuestion(
        question: 'What is the purpose of responsive web design?',
        options: [
          'To make websites work only on desktops',
          'To adapt layouts to different screen sizes',
          'To increase database storage',
          'To prevent users from scrolling',
        ],
        correctAnswer: 1,
        explanation: 'Responsive design allows a website layout to adapt to phones, tablets and desktops.',
      ),
      QuizQuestion(
        question: 'Which JavaScript method selects an element by its ID?',
        options: [
          'getElementById()',
          'getElementsByClass()',
          'selectElement()',
          'findByTag()',
        ],
        correctAnswer: 0,
        explanation: 'document.getElementById() selects an HTML element using its unique ID.',
      ),
    ],

    // ==========================================
    // CSF3253 - INTELLIGENT SYSTEMS
    // ==========================================

    'CSF3253': [
      QuizQuestion(
        question: 'What is Artificial Intelligence (AI)?',
        options: [
          'Technology that enables machines to perform tasks requiring human-like intelligence',
          'A type of computer hardware',
          'A method of storing files',
          'A programming language',
        ],
        correctAnswer: 0,
        explanation: 'AI enables machines to perform tasks such as learning, reasoning and problem-solving.',
      ),
      QuizQuestion(
        question: 'What is Machine Learning?',
        options: [
          'Manually programming every possible answer',
          'A subset of AI that learns patterns from data',
          'A method of repairing computers',
          'A type of operating system',
        ],
        correctAnswer: 1,
        explanation: 'Machine Learning allows systems to learn patterns from data and make predictions.',
      ),
      QuizQuestion(
        question: 'Which learning approach uses labelled training data?',
        options: [
          'Unsupervised Learning',
          'Reinforcement Learning',
          'Supervised Learning',
          'Random Learning',
        ],
        correctAnswer: 2,
        explanation: 'Supervised Learning trains a model using examples with known labels or answers.',
      ),
      QuizQuestion(
        question: 'What is the main purpose of a Decision Tree?',
        options: [
          'To organise computer files',
          'To make predictions using decision rules',
          'To increase internet speed',
          'To design user interfaces',
        ],
        correctAnswer: 1,
        explanation: 'A Decision Tree makes predictions by following decision rules from root to leaf.',
      ),
      QuizQuestion(
        question: 'What is the purpose of a training dataset?',
        options: [
          'To train a machine learning model',
          'To display the final user interface',
          'To store application passwords',
          'To test internet connectivity',
        ],
        correctAnswer: 0,
        explanation: 'The training dataset provides examples from which a model learns patterns.',
      ),
      QuizQuestion(
        question: 'What does a hidden layer do in a neural network?',
        options: [
          'Stores the computer operating system',
          'Processes inputs and learns patterns using neurons',
          'Displays images to users',
          'Connects the computer to Wi-Fi',
        ],
        correctAnswer: 1,
        explanation: 'Hidden layers transform information and learn patterns between the input and output layers.',
      ),
      QuizQuestion(
        question: 'What is overfitting in machine learning?',
        options: [
          'A model performs well on training data but poorly on unseen data',
          'A model has no training data',
          'A model always produces random answers',
          'A model uses too little computer memory',
        ],
        correctAnswer: 0,
        explanation: 'Overfitting happens when a model learns training data too closely and does not generalise well.',
      ),
      QuizQuestion(
        question: 'Which metric measures the proportion of correct predictions?',
        options: ['Recall', 'Precision', 'Accuracy', 'F1-score'],
        correctAnswer: 2,
        explanation: 'Accuracy measures the proportion of all predictions that are correct.',
      ),
      QuizQuestion(
        question: 'What is the purpose of a confusion matrix?',
        options: [
          'To visualise classification prediction results',
          'To store training images',
          'To create neural network layers',
          'To increase model processing speed',
        ],
        correctAnswer: 0,
        explanation: 'A confusion matrix compares actual and predicted classes, showing correct and incorrect classifications.',
      ),
      QuizQuestion(
        question: 'Which algorithm combines multiple decision trees to improve predictions?',
        options: [
          'Linear Regression',
          'Random Forest',
          'K-Nearest Neighbour',
          'Naive Bayes',
        ],
        correctAnswer: 1,
        explanation: 'Random Forest combines predictions from multiple decision trees to improve model performance.',
      ),
    ],

    // ==========================================
    // CSM3226 - MOBILE APPLICATION DEVELOPMENT
    // ==========================================

    'CSM3226': [
      QuizQuestion(
        question: 'What is a mobile application?',
        options: [
          'Software designed to run on mobile devices',
          'A computer motherboard',
          'A type of database server',
          'A desktop operating system',
        ],
        correctAnswer: 0,
        explanation: 'Mobile applications are software programs designed for devices such as smartphones and tablets.',
      ),
      QuizQuestion(
        question: 'Which component represents a single screen in a traditional Android application?',
        options: ['Activity', 'Database', 'Service Manager', 'Compiler'],
        correctAnswer: 0,
        explanation: 'An Activity commonly represents a single screen with a user interface in Android.',
      ),
      QuizQuestion(
        question: 'What is the purpose of an Intent in Android?',
        options: [
          'To define database tables',
          'To request an action or communicate between components',
          'To change screen brightness',
          'To compile Java code',
        ],
        correctAnswer: 1,
        explanation: 'An Intent can start an Activity, start a Service or request an action from another application.',
      ),
      QuizQuestion(
        question: 'Which Android component is commonly used to display a scrollable list of items?',
        options: ['TextView', 'ImageView', 'RecyclerView', 'Button'],
        correctAnswer: 2,
        explanation: 'RecyclerView efficiently displays large or dynamic lists by reusing item views.',
      ),
      QuizQuestion(
        question: 'What is the purpose of Room in Android development?',
        options: [
          'To manage local database storage',
          'To design application icons',
          'To handle screen navigation',
          'To connect Bluetooth devices',
        ],
        correctAnswer: 0,
        explanation: 'Room is a persistence library that provides an abstraction layer over SQLite.',
      ),
      QuizQuestion(
        question: 'Which storage option is suitable for saving simple key-value data in Android?',
        options: [
          'RecyclerView',
          'SharedPreferences',
          'ImageView',
          'Intent Filter',
        ],
        correctAnswer: 1,
        explanation: 'SharedPreferences stores small amounts of data as key-value pairs.',
      ),
      QuizQuestion(
        question: 'What is the AndroidManifest.xml file used for?',
        options: [
          'To store user photographs',
          'To declare application information and components',
          'To design every screen',
          'To store SQL queries only',
        ],
        correctAnswer: 1,
        explanation: 'The manifest declares important application information, components and permissions.',
      ),
      QuizQuestion(
        question: 'What happens when an Android Activity is recreated after a configuration change?',
        options: [
          'The application is permanently deleted',
          'The Activity is destroyed and created again',
          'The device automatically restarts',
          'All installed applications are closed',
        ],
        correctAnswer: 1,
        explanation: 'Configuration changes such as screen rotation can cause an Activity to be recreated.',
      ),
      QuizQuestion(
        question: 'What is the purpose of an API in mobile application development?',
        options: [
          'To allow applications to communicate with external services',
          'To increase screen resolution',
          'To replace the mobile operating system',
          'To create physical device components',
        ],
        correctAnswer: 0,
        explanation: 'APIs allow mobile applications to request and exchange data with other systems or services.',
      ),
      QuizQuestion(
        question: 'Which type of Intent is used to open a web page using another application?',
        options: [
          'Explicit Intent',
          'Implicit Intent',
          'Database Intent',
          'Static Intent',
        ],
        correctAnswer: 1,
        explanation: 'An implicit Intent describes an action, allowing a suitable application such as a browser to handle it.',
      ),
    ],
  };
}
