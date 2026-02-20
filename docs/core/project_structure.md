# Mahaly Stocktaking App - High-Level Project Structure

*   Overview of the root directories (`lib`, `assets`, `android`, `ios`, `macos`, `windows`, `test`).
*   Focus on the `lib` directory structure:

```mermaid
graph TD
    A[lib] --> B(main.dart);
    A --> C{Core Concepts};
    A --> D{Features};
    A --> E{Shared Components};

    C --> C1(const);
    C --> C2(l10n);
    C --> C3(utils);
    C --> C4(providers);
    C --> C5(models);
    C --> C6(widgets);
    C --> C7(screens);

    D --> D1(Auth);
    D --> D2(Sales);
    D --> D3(Products);
    D --> D4(Customers);
    D --> D5(Expenses);
    D --> D6(Reporting);
    D --> D7(... other features);

    E --> E1(models);
    E --> E2(widgets);
    E --> E3(utils);
    E --> E4(const);