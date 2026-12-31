# Contributing to Tautulli Remote

## Pull Requests
If you think you can contribute code to the Tautulli Remote repository, do not hesitate to submit a pull request.

### Branches
All pull requests should be based on the `develop` branch, to minimize cross merges. When you want to develop a new feature, clone the repository with `git clone origin/develop -b FEATURE_NAME`. Use meaningful commit messages.

### Dart Code

#### Compatibility
The code should work with the latest stable versions of Dart and Flutter.

#### Code conventions
Tautulli Remote works to follow the [Dart Style Guide](https://dart.dev/guides/language/effective-dart/style) using [Clean Architecture](https://blog.cleancoder.com/uncle-bob/2012/08/13/the-clean-architecture.html) and Test Driven Development.

#### Tests
Add tests for the behavior you change, both for when it works and for when it fails, and run `flutter test` before you open the pull request. Test folders match `lib/`, and code shared by tests is in `test/support/`. The full rules are under **Tests** in [`CLAUDE.md`](CLAUDE.md).

GitHub checks every pull request for formatting, analyzer warnings, up-to-date generated code and passing tests. If it is your first one, a maintainer has to approve the run. The commands and the Flutter version are in [`tests.yml`](.github/workflows/tests.yml).

Format only the files you changed. `dart format .` also rewrites generated files, and the check then fails.

#### Documentation
Document your code. Use doc comments, see [Effective Dart: Documentation](https://dart.dev/guides/language/effective-dart/documentation) for more information.

### User docs
The source of [docs.tautulliremote.com](https://docs.tautulliremote.com) is in [`website/`](website/README.md). If your change affects what users see or do, update the matching page in the same pull request. To fix a page on its own, use the **Edit this page** link at the bottom of it.
