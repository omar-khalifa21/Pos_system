final List<String> migrations = [

  // USERS TABLE
  '''
  CREATE TABLE users (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    username TEXT NOT NULL UNIQUE,
    password TEXT NOT NULL,
    isAdmin INTEGER NOT NULL DEFAULT 0,
    salary REAL DEFAULT 0,
    revenueThisMonth REAL DEFAULT 0, 
    bonus REAL DEFAULT 0,
    deduction REAL DEFAULT 0,
    totalPay REAL DEFAULT 0,
    isLoggedIn INTEGER DEFAULT 0
  );
  ''',

  // INITIAL ADMIN INSERT WITH FIXED ID = 1
  '''
  INSERT OR REPLACE INTO users (
    id, username, password, isAdmin, salary, bonus, deduction, totalPay
  ) VALUES (
    1, 'Shaimaa', 'SH012OH3050', 1, 0, 0, 0, 0
  );
  ''',
  // INITIAL ADMIN INSERT WITH FIXED ID = 2
  '''
  INSERT OR REPLACE INTO users (
    id, username, password, isAdmin, salary, bonus, deduction, totalPay
  ) VALUES (
    2, 'Omar123', '12345678', 1, 0, 0, 0, 0
  );
  ''',

  // ITEMS
  '''
  CREATE TABLE items (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    name TEXT NOT NULL UNIQUE,
    name_ar TEXT,
    price REAL NOT NULL       
  );
  ''',

  // DAILY INVENTORY TABLE
  '''
  CREATE TABLE daily_inventory (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    date TEXT NOT NULL UNIQUE
  );
  ''',

  // DAILY INVENTORY DETAILS
  '''
  CREATE TABLE inventory_line_items (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    dailyInventoryId INTEGER NOT NULL,
    itemId INTEGER NOT NULL,
    startingQty INTEGER NOT NULL,
    endingQty INTEGER NOT NULL,
    FOREIGN KEY(dailyInventoryId) REFERENCES daily_inventory(id),
    FOREIGN KEY(itemId) REFERENCES items(id)
  );
  ''',

  // ORDERS TABLE
  '''
  CREATE TABLE orders (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    userId INTEGER NOT NULL,
    timestamp TEXT NOT NULL,
    totalAmount REAL NOT NULL,
    paidAmount REAL NOT NULL,
    payment_method TEXT NOT NULL DEFAULT 'cash' CHECK(payment_method IN ('cash', 'visa', 'wallet')),
    FOREIGN KEY(userId) REFERENCES users(id)
  );
  ''',

  // ORDER LINE ITEMS
  '''
  CREATE TABLE order_line_items (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    orderId INTEGER NOT NULL,
    itemId INTEGER NOT NULL,
    quantity INTEGER NOT NULL,
    unitPrice REAL NOT NULL,
    createdAt TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,
    totalPrice REAL NOT NULL,
    FOREIGN KEY (orderId) REFERENCES orders(id),
    FOREIGN KEY (itemId) REFERENCES items(id)
  );
  ''',

  // RESERVATIONS TABLE
  '''
  CREATE TABLE reservations (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    CreatedBy TEXT NOT NULL,
    customerName TEXT NOT NULL,
    phoneNumber TEXT NOT NULL,
    orderDetails TEXT,
    totalPrice REAL NOT NULL,
    paidAmount REAL NOT NULL,
    pickupTime TEXT NOT NULL
  );
  ''',

  // SHIFT LOGS TABLE
  '''
  CREATE TABLE shift_logs (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    userId INTEGER NOT NULL,
    shiftDate TEXT NOT NULL,
    filePath TEXT NOT NULL,
    FOREIGN KEY(userId) REFERENCES users(id)
  );
  ''',

  // TOURISM COMPANIES TABLE ✅ FIXED VERSION
  '''
  CREATE TABLE tourism_companies (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    name TEXT NOT NULL,
    percentage INTEGER NOT NULL
  );
  ''',

  // CAKES (Arabic names fixed)
  '''
  INSERT INTO items (name, name_ar, price) VALUES ('cake 18', 'تورته 18', 280);
  ''',
  '''
  INSERT INTO items (name, name_ar, price) VALUES ('cake 20', 'تورته 20', 380);
  ''',
  '''
  INSERT INTO items (name, name_ar, price) VALUES ('cake 24', 'تورته 24', 550);
  ''',
  '''
  INSERT INTO items (name, name_ar, price) VALUES ('cake 26', 'تورته 26', 650);
  ''',
  '''
  INSERT INTO items (name, name_ar, price) VALUES ('cake 25x25', 'تورته 25x25', 750);
  ''',
  '''
  INSERT INTO items (name, name_ar, price) VALUES ('cake 20x30', 'تورته 20x30', 750);
  ''',
  '''
  INSERT INTO items (name, name_ar, price) VALUES ('cake 30x30', 'تورته 30x30', 950);
  ''',
  '''
  INSERT INTO items (name, name_ar, price) VALUES ('cake 30x40', 'تورته 30x40', 1400);
  ''',
  '''
  INSERT INTO items (name, name_ar, price) VALUES ('cake 40x40', 'تورته 40x40', 1950);
  ''',
  '''
  INSERT INTO items (name, name_ar, price) VALUES ('cake 40x60', 'تورته 40x60', 2850);
  ''',

  // DESSERTS
  '''
  INSERT INTO items (name, name_ar, price) VALUES ('Gato', 'جانو', 40);
  ''',
  '''
  INSERT INTO items (name, name_ar, price) VALUES ('Gato super', 'جانو سوبر', 60);
  ''',
  '''
  INSERT INTO items (name, name_ar, price) VALUES ('Eclair', 'اكلير', 50);
  ''',
  '''
  INSERT INTO items (name, name_ar, price) VALUES ('Cheescake', 'تشيركيك', 75);
  ''',
  '''
  INSERT INTO items (name, name_ar, price) VALUES ('Fudge cake', 'فادج كييك', 70);
  ''',
  '''
  INSERT INTO items (name, name_ar, price) VALUES ('Red velvet', 'ريد فيلفت', 70);
  ''',
  '''
  INSERT INTO items (name, name_ar, price) VALUES ('Swiss roll', 'سويس روال', 50);
  ''',
  '''
  INSERT INTO items (name, name_ar, price) VALUES ('Molten cake', 'مولتن كييك', 80);
  ''',
  '''
  INSERT INTO items (name, name_ar, price) VALUES ('Muffin', 'مافن', 45);
  ''',
  '''
  INSERT INTO items (name, name_ar, price) VALUES ('Waffle', 'وافل', 90);
  ''',
  '''
  INSERT INTO items (name, name_ar, price) VALUES ('Pancake', 'بان كييك', 110);
  ''',

  // DRINKS
  '''
  INSERT INTO items (name, name_ar, price) VALUES ('Turkish coffee', 'فهوة تركي', 40);
  ''',
  '''
  INSERT INTO items (name, name_ar, price) VALUES ('French coffee', 'فهوة فرنساوي', 55);
  ''',
  '''
  INSERT INTO items (name, name_ar, price) VALUES ('Espresso single', 'اسريسوسنجل', 55);
  ''',
  '''
  INSERT INTO items (name, name_ar, price) VALUES ('Espresso double', 'اسريسوديل', 75);
  ''',
  '''
  INSERT INTO items (name, name_ar, price) VALUES ('Red tea', 'شاي', 30);
  ''',
  '''
  INSERT INTO items (name, name_ar, price) VALUES ('Anise tea', 'ينسون', 30);
  ''',
  '''
  INSERT INTO items (name, name_ar, price) VALUES ('Green tea', 'شاي اخضر', 30);
  ''',
  '''
  INSERT INTO items (name, name_ar, price) VALUES ('Nescafe', 'نسكافيه', 70);
  ''',
  '''
  INSERT INTO items (name, name_ar, price) VALUES ('Latte', 'لاّنيه', 75);
  ''',
  '''
  INSERT INTO items (name, name_ar, price) VALUES ('Cappuccino', 'كابنشينو', 90);
  ''',
  '''
  INSERT INTO items (name, name_ar, price) VALUES ('Iced coffee', 'ابس كوفي', 110);
  ''',
  '''
  INSERT INTO items (name, name_ar, price) VALUES ('Iced mocha', 'ابس موكا', 115);
  ''',

  // ICE CREAM
  '''
  INSERT INTO items (name, name_ar, price) VALUES ('Chocolate', 'شوكولانة', 50);
  ''',
  '''
  INSERT INTO items (name, name_ar, price) VALUES ('Vanilla', 'فائيليا', 50);
  ''',
  '''
  INSERT INTO items (name, name_ar, price) VALUES ('Strawberry', 'فراولة', 50);
  ''',
  '''
  INSERT INTO items (name, name_ar, price) VALUES ('Mango', 'مانجا', 50);
  '''
];
