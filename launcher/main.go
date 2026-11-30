package main

import (
    _ "embed"
    "archive/zip"
    "fmt"
    "io"
    "os"
    "os/exec"
    "path/filepath"
    "strings"
    "syscall"
)

//go:embed FriendDropPayload.zip
var payload []byte

func main() {
    exe, err := os.Executable()
    if err != nil { fail(err) }
    base := filepath.Dir(exe)
    appDir := filepath.Join(base, "FriendDrop-v11-Patch")

    // If the EXE is in a protected folder, fall back to LocalAppData.
    if err := os.MkdirAll(appDir, 0755); err != nil {
        home, _ := os.UserHomeDir()
        appDir = filepath.Join(home, "AppData", "Local", "FriendDrop")
        if err := os.MkdirAll(appDir, 0755); err != nil { fail(err) }
    }

    marker := filepath.Join(appDir, "server", "server.js")
    if _, err := os.Stat(marker); os.IsNotExist(err) {
        if err := extractZip(payload, appDir); err != nil { fail(err) }
    }

    ps1 := filepath.Join(appDir, "START_FRIENDDROP.ps1")
    if _, err := os.Stat(ps1); err != nil { fail(fmt.Errorf("FriendDrop files are missing: %w", err)) }

    cmd := exec.Command("powershell.exe", "-NoProfile", "-ExecutionPolicy", "Bypass", "-File", ps1)
    cmd.Dir = appDir
    cmd.SysProcAttr = &syscall.SysProcAttr{HideWindow: false}
    cmd.Stdout = os.Stdout
    cmd.Stderr = os.Stderr
    if err := cmd.Run(); err != nil { fail(err) }
}

func extractZip(data []byte, dest string) error {
    tmp := filepath.Join(os.TempDir(), "FriendDropPayload.zip")
    if err := os.WriteFile(tmp, data, 0644); err != nil { return err }
    defer os.Remove(tmp)
    r, err := zip.OpenReader(tmp)
    if err != nil { return err }
    defer r.Close()
    for _, f := range r.File {
        name := filepath.Clean(f.Name)
        if strings.HasPrefix(name, "..") || filepath.IsAbs(name) { return fmt.Errorf("invalid archive path") }
        out := filepath.Join(dest, name)
        if !strings.HasPrefix(filepath.Clean(out), filepath.Clean(dest)) { return fmt.Errorf("invalid archive path") }
        if f.FileInfo().IsDir() { if err := os.MkdirAll(out, 0755); err != nil { return err }; continue }
        if err := os.MkdirAll(filepath.Dir(out), 0755); err != nil { return err }
        src, err := f.Open(); if err != nil { return err }
        dst, err := os.Create(out); if err != nil { src.Close(); return err }
        _, cpErr := io.Copy(dst, src)
        src.Close(); dst.Close()
        if cpErr != nil { return cpErr }
    }
    return nil
}

func fail(err error) {
    fmt.Fprintln(os.Stderr, "FriendDrop Launcher Error:", err)
    if strings.EqualFold(os.Getenv("FRIENDDROP_NO_PAUSE"), "1") { os.Exit(1) }
    exec.Command("cmd.exe", "/c", "pause").Run()
    os.Exit(1)
}
