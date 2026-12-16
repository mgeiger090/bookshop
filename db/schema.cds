namespace bookshop;

using {
  cuid,
  managed,
  Currency,
  Country,
  Language,
  sap.common.CodeList
} from '@sap/cds/common';

type BookStatusCode : String(1) enum {
  Draft    = 'D';
  InReview = 'R';
  Approved = 'A';
  Published = 'P';
  Archived = 'X';
}

type BookFormatCode : String(2) enum {
  Hardcover = 'HC';
  Paperback = 'PB';
  EBook     = 'EB';
}

entity BookStatuses : CodeList {
  key code        : BookStatusCode;
      criticality : Integer;
}

entity BookFormats : CodeList {
  key code : BookFormatCode;
}

@cds.search: { title, subtitle, keywords }
@assert.unique: { isbn: [isbn] }
entity Books : cuid, managed {
  isbn            : String(13);
  title           : String(200);
  subtitle        : String(200);
  authors         : Composition of many BookAuthors on authors.book = $self;
  publisher       : Association to Publishers;
  genre           : Association to Genres;
  language        : Language;
  releaseDate     : Date;
  @assert.range: [0, _]
  pages           : Integer;
  format          : Association to BookFormats;
  @assert.range: [(0), _]  @assert.range.message: 'PRICE_NOT_POSITIVE'
  price           : Decimal(9, 2);
  currency        : Currency default 'EUR';
  @assert.range: [0, _]  @assert.range.message: 'STOCK_NEGATIVE'
  stock           : Integer default 0;
  blurb           : LargeString;
  keywords        : String(500);
  @readonly
  status          : Association to BookStatuses default 'D';
  @readonly
  rejectionReason : String(1000);
  @readonly
  submittedBy     : String(255);
  @readonly
  lastEditedBy    : String(255);
  @readonly
  history         : Composition of many StatusChanges on history.book = $self;
  orders          : Association to many Orders on orders.book = $self;
  lowStock        : Boolean = stock <= 5;
  isRejected      : Boolean = rejectionReason is not null;
}

@assert.unique: { bookAuthor: [book, author] }
entity BookAuthors : cuid {
  book     : Association to Books;
  @mandatory
  author   : Association to Authors;
  position : Integer;
}

entity Authors : cuid, managed {
  @mandatory
  name        : String(200);
  @mandatory
  dateOfBirth : Date;
  @assert: (case when dateOfDeath < dateOfBirth then 'DEATH_BEFORE_BIRTH' end)
  dateOfDeath : Date;
  @mandatory
  nationality : Country;
  biography   : LargeString;
  books       : Association to many BookAuthors on books.author = $self;
}

entity Genres : cuid {
  @mandatory
  name      : String(100);
  @Core.Immutable
  parent    : Association to Genres;
  @readonly
  fullName  : String(500);
  children  : Association to many Genres on children.parent = $self;
  ancestors : Association to many GenreAncestors on ancestors.genre = $self;
  editors   : Composition of many EditorGenres on editors.genre = $self;
  books     : Association to many Books on books.genre = $self;
}

/** Closure table: every genre is its own ancestor. */
entity GenreAncestors {
  key genre    : Association to Genres;
  key ancestor : Association to Genres;
}

@assert.unique: { userGenre: [user, genre] }
entity EditorGenres : cuid {
  @mandatory
  user  : String(255);
  @mandatory
  genre : Association to Genres;
}

@assert.unique: { name: [name] }
entity Publishers : cuid {
  @mandatory
  name : String(200);
}

entity StatusChanges : cuid {
  book       : Association to Books;
  fromStatus : Association to BookStatuses;
  toStatus   : Association to BookStatuses;
  @mandatory
  changedAt  : Timestamp;
  changedBy  : String(255);
  comment    : String(1000);
}

entity Orders : cuid, managed {
  @mandatory
  book      : Association to Books;
  @assert.range: [1, _]  @assert.range.message: 'QUANTITY_TOO_LOW'
  quantity  : Integer;
  price     : Decimal(9, 2);
  currency  : Currency;
  customer  : String(255);
  orderedAt : Timestamp;
}
