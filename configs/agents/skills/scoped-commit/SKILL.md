---
name: scoped-commit
description: Scoped Commits format for git commit messages, `<scope>: <description>`. Use when committing in a project that uses scoped commits, or when asked for a scoped commit message.
---

# Scoped Commits

Scoped Commits is a loose standard for formatting commit messages that
focuses on making the commit log quickly understandable to contributors.

Normal commit messages should be formatted as follows:

```
<scope>: <description>

[optional body]

[optional trailer(s)]
```

- `<scope>` --- the subsystem, area, or module that the commit touches
- `<description>` --- a short description of the changes made
- `[optional body]` --- detailed information about the changes
- `[optional trailer(s)]` --- additional metadata about the commit

Reverts, merges, and other special commits can be formatted however you like.

Projects using Scoped Commits often provide additional rules defining the valid
scopes and how to format the description, body, and trailers of the commit
message. Projects may also choose to enforce formatting rules for special
commits.

## Examples

### Linux

```
i2c: virtio: mark device ready before registering the adapter
```

```diff
diff --git a/drivers/i2c/busses/i2c-virtio.c b/drivers/i2c/busses/i2c-virtio.c
index 7b0b0bff80005d..5da6fef92bec36 100644
--- a/drivers/i2c/busses/i2c-virtio.c
+++ b/drivers/i2c/busses/i2c-virtio.c
@@ -222,6 +222,8 @@ static int virtio_i2c_probe(struct virtio_device *vdev)
 	 */
 	ACPI_COMPANION_SET(&vi->adap.dev, ACPI_COMPANION(vdev->dev.parent));
 
+	virtio_device_ready(vdev);
+
 	ret = i2c_add_adapter(&vi->adap);
 	if (ret)
 		virtio_i2c_del_vqs(vdev);
```

[Formatting Documentation](https://www.kernel.org/doc/html/v4.14/process/submitting-patches.html)

### FreeBSD

```
linuxulator: Return EINVAL for invalid inotify flags
```

```diff
diff --git a/sys/compat/linux/linux_file.c b/sys/compat/linux/linux_file.c
index 30e79a53ad2a26..9a1f21d5feb762 100644
--- a/sys/compat/linux/linux_file.c
+++ b/sys/compat/linux/linux_file.c
@@ -2034,23 +2034,17 @@ _Static_assert(LINUX_IN_ONESHOT == IN_ONESHOT,
 _Static_assert(LINUX_IN_EXCL_UNLINK == IN_EXCL_UNLINK,
     "IN_EXCL_UNLINK mismatch");
 
-static int
-linux_inotify_watch_flags(int l_flags)
-{
-	if ((l_flags & ~(LINUX_IN_ALL_EVENTS | LINUX_IN_ALL_FLAGS)) != 0) {
-		linux_msg(NULL, "inotify_add_watch unsupported flags 0x%x",
-		    l_flags);
-	}
-
-	return (l_flags);
-}
-
 int
 linux_inotify_add_watch(struct thread *td,
     struct linux_inotify_add_watch_args *args)
 {
+	if ((args->mask & ~(LINUX_IN_ALL_EVENTS | LINUX_IN_ALL_FLAGS)) != 0) {
+		linux_msg(NULL, "inotify_add_watch unsupported flags 0x%x",
+		    args->mask);
+		return (EINVAL);
+	}
 	return (kern_inotify_add_watch(args->fd, AT_FDCWD, args->pathname,
-	    linux_inotify_watch_flags(args->mask), td));
+	    args->mask, td));
 }
 
 int
```

[Formatting Documentation](https://freebsdfoundation.org/wp-content/uploads/2020/11/Writing-Commit-Messages.pdf)

### Git

```
gitlab-ci: update macOS image
```

```diff
diff --git a/.gitlab-ci.yml b/.gitlab-ci.yml
index 1c6777acf37977..e0b9a0d82b684f 100644
--- a/.gitlab-ci.yml
+++ b/.gitlab-ci.yml
@@ -104,10 +104,10 @@ test:osx:
         image: macos-15-xcode-16
         CC: clang
       - jobname: osx-reftable
-        image: macos-15-xcode-16
+        image: macos-26-xcode-26
         CC: clang
       - jobname: osx-meson
-        image: macos-15-xcode-16
+        image: macos-26-xcode-26
         CC: clang
   artifacts:
     paths:
```

[Formatting Documentation](https://git-scm.com/docs/SubmittingPatches)

### Go

```
net/http/cookiejar: add godoc links
```

```diff
diff --git a/src/net/http/cookiejar/jar.go b/src/net/http/cookiejar/jar.go
index db6bcddb268045..f4e211aceddeb8 100644
--- a/src/net/http/cookiejar/jar.go
+++ b/src/net/http/cookiejar/jar.go
@@ -2,7 +2,9 @@
 // Use of this source code is governed by a BSD-style
 // license that can be found in the LICENSE file.
 
-// Package cookiejar implements an in-memory RFC 6265-compliant http.CookieJar.
+// Package cookiejar implements an in-memory [RFC 6265]-compliant [http.CookieJar].
+//
+// [RFC 6265]: https://www.rfc-editor.org/info/rfc6265
 package cookiejar
 
 import (
@@ -33,7 +35,7 @@ import (
 // set a cookie for bar.com.
 //
 // A public suffix list implementation is in the package
-// golang.org/x/net/publicsuffix.
+// [golang.org/x/net/publicsuffix].
 type PublicSuffixList interface {
 	// PublicSuffix returns the public suffix of domain.
 	//
@@ -48,7 +50,7 @@ type PublicSuffixList interface {
 	String() string
 }
 
-// Options are the options for creating a new Jar.
+// Options are the options for creating a new [Jar].
 type Options struct {
 	// PublicSuffixList is the public suffix list that determines whether
 	// an HTTP server can set a cookie for a domain.
@@ -59,7 +61,7 @@ type Options struct {
 	PublicSuffixList PublicSuffixList
 }
 
-// Jar implements the http.CookieJar interface from the net/http package.
+// Jar implements the [net/http.CookieJar] interface.
 type Jar struct {
 	psList PublicSuffixList
 
```

[Formatting Documentation](https://go.dev/wiki/CommitMessage)

### nixpkgs

```
xwayland: 24.1.11 -> 24.1.12
```

```diff
diff --git a/pkgs/by-name/xw/xwayland/package.nix b/pkgs/by-name/xw/xwayland/package.nix
index 0a36d95259195a..3cbc38b3f22336 100644
--- a/pkgs/by-name/xw/xwayland/package.nix
+++ b/pkgs/by-name/xw/xwayland/package.nix
@@ -56,11 +56,11 @@
 
 stdenv.mkDerivation (finalAttrs: {
   pname = "xwayland";
-  version = "24.1.11";
+  version = "24.1.12";
 
   src = fetchurl {
     url = "mirror://xorg/individual/xserver/xwayland-${finalAttrs.version}.tar.xz";
-    hash = "sha256-JxFaGogZB4QJv2/s/rdyToE3vTZCbecAWls6rgohOP8=";
+    hash = "sha256-bfAsURuSwbmEhzTZ0bA6TCT4N1ujytpE6WhKIbX3jiE=";
   };
 
   postPatch = ''
```

[Formatting Documentation](https://github.com/NixOS/nixpkgs/blob/master/CONTRIBUTING.md)
