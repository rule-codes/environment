# environment

Use this package when your code reads or sets process environment variables, wants a test or task to see different values without changing the real environment, or loads a dotenv file.

Class: composition.

Licence: AGPL 3.0 only, or the [commercial licence](https://rule.codes/licence), from €1,000 a year.

## Install

- `.package(url: "https://github.com/rule-codes/environment", branch: "main")`
- `.product(name: "Environment", package: "environment")`
- `.product(name: "Environment Test", package: "environment")`, which needs `traits: ["Test"]` on the `.package` line
- `.product(name: "Environment Test Apple", package: "environment")`, which needs `traits: ["TestApple"]` on the `.package` line
- `.product(name: "Environment Interface", package: "environment")`, which needs `traits: ["Interface"]` on the `.package` line
- `.product(name: "Environment Dependency", package: "environment")`, which needs `traits: ["Dependency"]` on the `.package` line

## Products

- `Environment` (library)
- `Environment Test` (library)
- `Environment Test Apple` (library)
- `Environment Interface` (library)
- `Environment Dependency` (library)

## Traits

- `Test`
- `TestApple`
- `Interface`
- `Dependency`

## Platforms

- macOS 27
- iOS 27
- tvOS 27
- watchOS 27
- visionOS 27

## Interface

### Environment

- `Environment` (enum)
- `Environment.Dotenv` (struct)
- `Environment.Dotenv.Error` (enum)
- `Environment.Name` (struct)
- `Environment.Name.Error` (enum)
- `Environment.Read` (struct)
- `Environment.Snapshot` (struct)
- `Environment.Task` (struct)
- `Environment.Write` (struct)

### Environment_Dependency

- `Environment.Key` (enum)
- `Environment.Key.Value` (typealias)
