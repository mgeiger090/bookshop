using bookshop from '../db/schema';

// Shared UI conventions for all apps: German labels, texts for associations, value helps, criticality.

// ---------------------------------------------------------------- Books

annotate bookshop.Books with @title: '{i18n>Book}' {
  ID              @UI.Hidden;
  isbn            @title: '{i18n>isbn}';
  title           @title: '{i18n>title}';
  subtitle        @title: '{i18n>subtitle}';
  authors         @title: '{i18n>authors}';
  publisher       @title: '{i18n>publisher}'  @Common.Text: publisher.name  @Common.TextArrangement: #TextOnly;
  genre           @title: '{i18n>genre}'      @Common.Text: genre.fullName  @Common.TextArrangement: #TextOnly;
  language        @title: '{i18n>language}'   @Common.Text: language.name   @Common.TextArrangement: #TextOnly;
  releaseDate     @title: '{i18n>releaseDate}';
  pages           @title: '{i18n>pages}';
  format          @title: '{i18n>format}'     @Common.Text: format.name     @Common.TextArrangement: #TextOnly
                  @Common.ValueListWithFixedValues;
  price           @title: '{i18n>price}'      @Measures.ISOCurrency: currency_code;
  currency        @title: '{i18n>currency}';
  stock           @title: '{i18n>stock}';
  blurb           @title: '{i18n>blurb}'      @UI.MultiLineText;
  keywords        @title: '{i18n>keywords}';
  status          @title: '{i18n>status}'     @Common.Text: status.name     @Common.TextArrangement: #TextOnly
                  @Common.ValueListWithFixedValues;
  rejectionReason @title: '{i18n>rejectionReason}' @UI.MultiLineText;
  submittedBy     @title: '{i18n>submittedBy}';
  lastEditedBy    @title: '{i18n>lastEditedBy}';
  history         @title: '{i18n>history}';
  orders          @title: '{i18n>orders}';
  lowStock        @title: '{i18n>lowStock}';
  isRejected      @title: '{i18n>isRejected}';
}

// Status colours (FR-031), low stock (FR-032) and rejected marker, referenced by the apps' line items and headers
annotate bookshop.Books with @(
  UI.DataPoint #status    : { Value: status_code, Title: '{i18n>status}', Criticality: status.criticality },
  UI.DataPoint #stock     : { Value: stock, Title: '{i18n>stock}', Criticality: (lowStock ? 2 : 0) },
  UI.DataPoint #rejected  : { Value: isRejected, Title: '{i18n>isRejected}', Criticality: (isRejected ? 1 : 0) },
);

annotate bookshop.BookAuthors with @title: '{i18n>BookAuthor}' {
  ID       @UI.Hidden;
  book     @title: '{i18n>book}' @UI.Hidden;
  author   @title: '{i18n>author}'   @Common.Text: author.name  @Common.TextArrangement: #TextOnly;
  position @title: '{i18n>position}';
};

annotate bookshop.BookAuthors with @UI.PresentationVariant: {
  SortOrder     : [{ Property: position, Descending: false }],
  Visualizations: ['@UI.LineItem']
};

// ---------------------------------------------------------------- Master data

annotate bookshop.Authors with @title: '{i18n>Author}' @cds.odata.valuelist {
  ID          @UI.Hidden  @Common.Text: name  @Common.TextArrangement: #TextOnly;
  name        @title: '{i18n>name}';
  dateOfBirth @title: '{i18n>dateOfBirth}';
  dateOfDeath @title: '{i18n>dateOfDeath}';
  nationality @title: '{i18n>nationality}';
  biography   @title: '{i18n>biography}' @UI.MultiLineText;
  books       @title: '{i18n>Books}';
};

annotate bookshop.Genres with @title: '{i18n>GenreTitle}' @cds.odata.valuelist {
  ID        @UI.Hidden  @Common.Text: fullName  @Common.TextArrangement: #TextOnly;
  name      @title: '{i18n>name}';
  parent    @title: '{i18n>parent}'  @Common.Text: parent.fullName  @Common.TextArrangement: #TextOnly;
  fullName  @title: '{i18n>fullName}';
  children  @title: '{i18n>children}';
  editors   @title: '{i18n>editors}';
  books     @title: '{i18n>Books}';
};

annotate bookshop.GenreAncestors with {
  genre    @title: '{i18n>genre}'     @Common.Text: genre.fullName     @Common.TextArrangement: #TextOnly;
  ancestor @title: '{i18n>ancestor}'  @Common.Text: ancestor.fullName  @Common.TextArrangement: #TextOnly;
};

annotate bookshop.EditorGenres with @title: '{i18n>EditorGenre}' {
  ID    @UI.Hidden;
  user  @title: '{i18n>user}';
  genre @title: '{i18n>genre}'  @Common.Text: genre.fullName  @Common.TextArrangement: #TextOnly;
};

annotate bookshop.Publishers with @title: '{i18n>PublisherTitle}' @cds.odata.valuelist {
  ID   @UI.Hidden  @Common.Text: name  @Common.TextArrangement: #TextOnly;
  name @title: '{i18n>name}';
};

annotate bookshop.BookStatuses with @title: '{i18n>BookStatus}' {
  criticality @title: '{i18n>criticality}';
};

annotate bookshop.BookFormats with @title: '{i18n>BookFormat}';

// ---------------------------------------------------------------- History and orders

annotate bookshop.StatusChanges with @title: '{i18n>StatusChange}' {
  ID         @UI.Hidden;
  book       @title: '{i18n>book}' @UI.Hidden;
  fromStatus @title: '{i18n>fromStatus}'  @Common.Text: fromStatus.name  @Common.TextArrangement: #TextOnly;
  toStatus   @title: '{i18n>toStatus}'    @Common.Text: toStatus.name    @Common.TextArrangement: #TextOnly;
  changedAt  @title: '{i18n>changedAt}';
  changedBy  @title: '{i18n>changedBy}';
  comment    @title: '{i18n>comment}';
};

annotate bookshop.StatusChanges with @(
  UI.LineItem: [
    { Value: changedAt },
    { Value: fromStatus_code },
    { Value: toStatus_code },
    { Value: changedBy },
    { Value: comment },
  ],
  UI.PresentationVariant: {
    SortOrder     : [{ Property: changedAt, Descending: false }],
    Visualizations: ['@UI.LineItem']
  },
);

annotate bookshop.Orders with @title: '{i18n>Order}' {
  ID        @UI.Hidden;
  book      @title: '{i18n>book}'      @Common.Text: book.title  @Common.TextArrangement: #TextOnly;
  quantity  @title: '{i18n>quantity}';
  price     @title: '{i18n>price}'     @Measures.ISOCurrency: currency_code;
  currency  @title: '{i18n>currency}';
  customer  @title: '{i18n>customer}';
  orderedAt @title: '{i18n>orderedAt}';
};
