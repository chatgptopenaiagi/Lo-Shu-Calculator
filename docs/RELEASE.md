# Release checklist

[Lo Shu Calculator](../README.md)　/　**English** · [Română](ro/RELEASE.md) · [Deutsch](de/RELEASE.md)

## Before creating a tag

1. Confirm the GitHub identity, repository ownership and authorization for publication. Work from a reviewed branch. Check that the release and tag do not exist. Update version strings, build number, direct links, schema compatibility and translated notes together. Keep the public workflows read-only. Require passing [CI](https://github.com/chatgptopenaiagi/Lo-Shu-Calculator/actions/workflows/ci.yml) for the chosen revision.
2. Run [the build](BUILDING.md) and [verification](VERIFICATION.md) including the actual signed files. Use only dedicated devices or disposable emulators. Include a clean wheel installation and test the installer and portable ZIP separately. Do not mix previous artifacts into `dist/`. Document environments and gaps. If a critical check is missing, label the release as a prerelease and describe the limitation.
3. Review the 13 platform files. Record measured sizes, SHA-256 digests and scoped results in `reports/verification/platforms.json`. The packer refuses changed files. Rebuilding can change bytes, particularly signatures. Repeat the affected tests before changing the evidence. Review the public screenshots, third-party notices, all staged paths, diffs and history for secrets or personal data. Commit only source and public evidence. Keep the tree clean.

For the Windows and Android release, build from a clean, short staging root without personal directory names. Flutter can embed the generated plugin registry URI in the compiled application. Keep the Pub cache on the same volume as the Android build. The packer checks native Flutter libraries for sensitive path and credential patterns.

```powershell
python scripts/audit.py
python scripts/audit.py --commit HEAD
./scripts/Package-Release.ps1
./scripts/Verify-Release.ps1
```

The first audit also works on the index before committing. Packaging uses Git archive at HEAD and produces 19 release files. The documentation ZIP contains three guides for each topic, screenshots and verification records. The full ZIP has its own internal checksum list and a copy of the build receipt. The external list covers the other 18 files, including the complete archive. A checksum cannot include itself.

## Publish and verify

Use a draft attached to the reviewed commit. Upload the 19 files individually. Compare names, sizes and server digests with local files before publishing. Use the contents of `RELEASE-NOTES.md` for the description. Keep the Android identity private. Distribution uses GitHub Releases. There is no automatic registry or store upload.

```powershell
./scripts/Verify-Release.ps1 -Public
```

The public check downloads every asset anonymously, verifies public visibility, resolves the tag and checks the receipt, archive contents, links and both sets of hashes. It compares with local files and writes `.work/public-check.json`. The [release workflow](https://github.com/chatgptopenaiagi/Lo-Shu-Calculator/actions/workflows/release.yml) independently runs the download verification without a local build. Archive the evidence privately. If a published file is defective, document the issue and release a corrected version under a new tag.

After the archive checks, the workflow launches the downloaded desktop packages on hosted Windows x64, Linux x86_64 and Linux ARM64. Each runner compares the size and SHA-256 with the values in the checked-out source before executing a package. Consult the specific run for its result. To repeat the launch locally, use `python scripts/retest_downloads.py --local dist` on a prepared desktop test host.
