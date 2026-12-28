---
name: write-tests
description: Write or extend tests for a change, class, service or endpoint using the tester agent, then run them. Use when new code lacks tests or the user asks for test coverage.
argument-hint: <file, class, service or feature>
---

Write tests for $ARGUMENTS.

1. Find the subproject's existing test framework and conventions (e.g. JUnit/Mockito under `src/test/java` for Maven/Gradle services, Jest for JS/TS apps). Never introduce a new test framework without approval.
2. Delegate to the `tester` agent with the target files and those conventions.
3. Run the subproject's test command (`mvn test`, `./gradlew test`, `npm test`, `pnpm test`) and fix failures caused by the new tests.
4. Summarize what is covered and what is still untested.
