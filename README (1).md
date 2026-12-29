# Cloud Folder Organizer

A lightweight Windows Batch utility that scans your **OneDrive** (or local user) folders and **Dropbox** directory for misplaced or unorganized files, letting you delete, move, or skip them interactively.

## Features

- **Automatic Folder Detection:** Automatically finds your OneDrive (`Pictures`, `Music`, `Documents`) and `Dropbox` paths, falling back to local `%USERPROFILE%` folders if OneDrive isn't configured.
- **Extension Filtering:** Flags files inside `Pictures`, `Music`, and `Documents` that don't match expected file types.
- **Dropbox Folder Filtering:** Scans Dropbox for `.pdf` and `.docx` files located outside your designated keep folder.
- **Interactive Cleanup:** Prompt-by-prompt control to **[D]elete**, **[M]ove** (creating destination folders automatically), or **[S]kip** each flagged file.

## Setup & Usage

1. **Clone or download** this repository to your Windows PC.
2. **Add your key file:** Place `Key-paid.key` in the **same folder** as `organizer.bat`.
3. **Configure settings (optional):** Open `organizer.bat` in a text editor and adjust the variables at the top:
   - `KEY_FILENAME` — Name of the required key file (`Key-paid.key` by default).
   - `DROPBOX_KEEP_FOLDER` — Subfolder name inside Dropbox where `.pdf` and `.docx` files are allowed (`School` by default).
   - `PIC_EXTS`, `MUS_EXTS`, `DOC_EXTS` — Allowed file extensions for each folder.
4. **Run:** Double-click `organizer.bat` or run it from Command Prompt.

## Warning

> Choosing **[D]elete permanently** runs `del /F /Q`, which bypasses the Windows Recycle Bin. Use **[M]ove** or **[S]kip** if you are unsure about a file.
