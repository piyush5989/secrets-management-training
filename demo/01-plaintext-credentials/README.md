# Demo 01 — Plain-text Credentials and Artifact Exposure

## Objective

Show that a copy of the packaged Employee Service JAR is enough to read its
dummy database credentials. Think of the JAR as a lunchbox with a sticky note
inside. Closing the lid keeps everything together, but anyone who opens the
lunchbox can read the note.

## Live demo in PowerShell

Run from the repository root with Java 21. Use this training project and its
disposable credentials. The demo works offline once Maven dependencies are
cached and does not require a running database.

1. Show the training source and package the application with the Maven Wrapper.

   ```powershell
   Get-Content .\src\main\resources\application.properties
   $demoBuild = Join-Path ([IO.Path]::GetTempPath()) ("employee-demo-build-" + [guid]::NewGuid())
   New-Item -ItemType Directory -Path $demoBuild | Out-Null
   Copy-Item -Path .\.mvn, .\mvnw.cmd, .\pom.xml, .\src -Destination $demoBuild -Recurse
   Push-Location $demoBuild
   try {
       .\mvnw.cmd package
       if ($LASTEXITCODE -ne 0) { throw 'Packaging failed.' }
   } finally {
       Pop-Location
   }
   $trainingJar = Join-Path $demoBuild 'target\employee-service-0.0.1-SNAPSHOT.jar'
   ```

   Expect Maven to report `BUILD SUCCESS`. The temporary build directory
   avoids replacing the JAR if the employee service is running on Windows.

2. List the JAR entry, then extract just that entry into a unique temporary
   directory and display its datasource settings.

   ```powershell
   jar tf $trainingJar | Select-String '^BOOT-INF/classes/application\.properties$'
   $extracted = & .\demo\01-plaintext-credentials\Inspect-TrainingJar.ps1 -JarPath $trainingJar
   ```

   Expect the listing to show `BOOT-INF/classes/application.properties`. The
   script prints the extracted path and these exact settings.

   ```text
   spring.datasource.url=jdbc:postgresql://localhost:5432/employee_db
   spring.datasource.username=employee_app
   spring.datasource.password=training-password
   ```

3. Confirm that the extracted file matches the source, then clean up.

   ```powershell
   $sourceHash = (Get-FileHash -LiteralPath '.\src\main\resources\application.properties').Hash
   $artifactHash = (Get-FileHash -LiteralPath $extracted.FullName).Hash
   $sourceHash -eq $artifactHash
   Remove-Item -LiteralPath $extracted.FullName
   Remove-Item -LiteralPath $extracted.DirectoryName
   ```

   Expect `True` and no output from cleanup. The packaged JAR stays in the
   temporary build directory (`$demoBuild`) for reuse during training.

## Participant questions

| Ask | Expected answer |
| --- | --- |
| What does someone need to read the password? | A copy of the JAR and an archive reader. The application and database can be stopped. |
| Does the localhost binding protect the password inside the JAR? | It limits network access to the running service. Anyone with the file can still read the password. |
| What if we remove the source line after distributing the JAR? | Existing copies still contain the old value. |
| Does using a non-superuser help? | It limits what the account can do. Its database privileges are still available to someone who can connect with its credentials. |

## Risks and takeaways

CI artifacts, artifact repositories, and deployment copies can all carry the
same plain-text credential. Each retained copy can expose it to people who have
access to the artifact but lack access to the source repository. A real
credential could be used wherever it is valid and the database is reachable.
Packaging provides no confidentiality. Treat real credentials found in
distributed artifacts as exposed, even after the source file changes.

## Five-minute trainer guide

| Time | Say and do |
| --- | --- |
| 0:00–1:00 | Use the lunchbox analogy. Show the dummy config and start the build. |
| 1:00–2:00 | Ask what someone would need to read the password. List the JAR entry and point out its path. |
| 2:00–3:00 | Run the script and pause on the password line. Ask whether localhost changes what a JAR recipient can read. |
| 3:00–4:00 | Compare hashes. Ask what happens to older artifacts if the source changes. Name the places those copies can persist. |
| 4:00–5:00 | Discuss what the limited database role protects. Remove the extracted file and recap that a JAR packages configuration in readable form. |
