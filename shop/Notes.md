# Practice 9: Put It High, Subscribe Low

## Level 1: Lifted state
- Total in the badge (prop drilling): changed 2 constructors
  (BooksScreen, CartBadge) in 3 files (main.dart, books_screen.dart,
  cart_badge.dart). BooksScreen only carries `total`, it never uses it.
- One tap on Add printed 7 lines: 1 × "BooksScreen build" + 6 × "row …".
  setState in Shell rebuilds everything below it.

## Level 3: Provider errors
- Loud (context.watch in onPressed):
-EXCEPTION CAUGHT BY GESTURE-
  The following assertion was thrown while handling a gesture:
  Tried to listen to a value exposed with provider, from outside of the widget tree.
- Silent (context.read in the badge's build): no error, the app runs,
  but the badge stays at 0 forever - nothing subscribed to the Cart

## Level 4: Badge rebuilds, 3 presses on +
- With context.watch<Cart>(): 3 "badge build"
- With context.select<Cart, int>((c) => c.count): 0 "badge build"
  (removing a book: 1)

## Where does it live?
- The cart - provided: both routes and the badge need it, so it sits
  in a ChangeNotifierProvider above MaterialApp.
- Search text in the Books AppBar - ephemeral: only BooksScreen uses it;
  losing it when the screen closes is fine (State of BooksScreen).
- Cart total expanded/collapsed - ephemeral: pure UI of one screen,
  no other widget cares.
- Theme mode (dark-mode switch) - provided: MaterialApp reads it
  (themeMode), so it must live above MaterialApp, and a switch deep in
  the app must change it.