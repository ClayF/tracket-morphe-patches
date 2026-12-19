.class public final Lcom/tracket/app/ProjectBackup;
.super Ljava/lang/Object;


# direct methods
.method public constructor <init>()V
    .locals 0

    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    return-void
.end method


# static methods
.method private static addEntry(Ljava/util/zip/ZipOutputStream;Ljava/io/File;Ljava/lang/String;)V
    .locals 4

    new-instance v0, Ljava/util/zip/ZipEntry;

    invoke-direct {v0, p2}, Ljava/util/zip/ZipEntry;-><init>(Ljava/lang/String;)V

    invoke-virtual {p1}, Ljava/io/File;->lastModified()J
    move-result-wide v1

    invoke-virtual {v0, v1, v2}, Ljava/util/zip/ZipEntry;->setTime(J)V

    invoke-virtual {p0, v0}, Ljava/util/zip/ZipOutputStream;->putNextEntry(Ljava/util/zip/ZipEntry;)V

    new-instance v1, Ljava/io/FileInputStream;

    invoke-direct {v1, p1}, Ljava/io/FileInputStream;-><init>(Ljava/io/File;)V

    invoke-static {v1, p0}, Lcom/tracket/app/ProjectBackup;->copy(Ljava/io/InputStream;Ljava/io/OutputStream;)V

    invoke-virtual {v1}, Ljava/io/InputStream;->close()V

    invoke-virtual {p0}, Ljava/util/zip/ZipOutputStream;->closeEntry()V

    return-void
.end method

.method private static addTree(Ljava/util/zip/ZipOutputStream;Ljava/io/File;Ljava/lang/String;)V
    .locals 6

    invoke-virtual {p1}, Ljava/io/File;->isDirectory()Z
    move-result v0

    if-eqz v0, :cond_files

    invoke-virtual {p1}, Ljava/io/File;->listFiles()[Ljava/io/File;
    move-result-object v0

    if-eqz v0, :cond_files

    array-length v1, v0

    const/4 v2, 0x0

    :goto_loop
    if-ge v2, v1, :cond_files

    aget-object v3, v0, v2

    new-instance v4, Ljava/lang/StringBuilder;

    invoke-direct {v4}, Ljava/lang/StringBuilder;-><init>()V

    invoke-virtual {v4, p2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    const-string v5, "/"

    invoke-virtual {v4, v5}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v3}, Ljava/io/File;->getName()Ljava/lang/String;
    move-result-object v5

    invoke-virtual {v4, v5}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v4}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;
    move-result-object v4

    invoke-static {p0, v3, v4}, Lcom/tracket/app/ProjectBackup;->addTree(Ljava/util/zip/ZipOutputStream;Ljava/io/File;Ljava/lang/String;)V

    add-int/lit8 v2, v2, 0x1

    goto :goto_loop

    :cond_files
    invoke-virtual {p1}, Ljava/io/File;->isFile()Z
    move-result v0

    if-eqz v0, :cond_end

    invoke-static {p0, p1, p2}, Lcom/tracket/app/ProjectBackup;->addEntry(Ljava/util/zip/ZipOutputStream;Ljava/io/File;Ljava/lang/String;)V

    :cond_end
    return-void
.end method

.method private static copy(Ljava/io/InputStream;Ljava/io/OutputStream;)V
    .locals 3

    const/16 v0, 0x2000

    new-array v0, v0, [B

    :goto_loop
    invoke-virtual {p0, v0}, Ljava/io/InputStream;->read([B)I
    move-result v1

    if-lez v1, :cond_ret

    const/4 v2, 0x0

    invoke-virtual {p1, v0, v2, v1}, Ljava/io/OutputStream;->write([BII)V

    goto :goto_loop

    :cond_ret
    return-void
.end method

.method public static export(Landroid/content/Context;Landroid/net/Uri;)V
    .locals 6

    invoke-virtual {p0}, Landroid/content/Context;->getContentResolver()Landroid/content/ContentResolver;
    move-result-object v0

    const-string v1, "w"

    invoke-virtual {v0, p1, v1}, Landroid/content/ContentResolver;->openOutputStream(Landroid/net/Uri;Ljava/lang/String;)Ljava/io/OutputStream;
    move-result-object v0

    :try_start
    new-instance v1, Ljava/util/zip/ZipOutputStream;

    new-instance v3, Ljava/io/BufferedOutputStream;

    invoke-direct {v3, v0}, Ljava/io/BufferedOutputStream;-><init>(Ljava/io/OutputStream;)V

    invoke-direct {v1, v3}, Ljava/util/zip/ZipOutputStream;-><init>(Ljava/io/OutputStream;)V

    invoke-virtual {p0}, Landroid/content/Context;->getDataDir()Ljava/io/File;
    move-result-object v3

    new-instance v4, Ljava/io/File;

    const-string v5, "projects"

    invoke-direct {v4, v3, v5}, Ljava/io/File;-><init>(Ljava/io/File;Ljava/lang/String;)V

    const-string v5, "data/projects"

    invoke-static {v1, v4, v5}, Lcom/tracket/app/ProjectBackup;->addTree(Ljava/util/zip/ZipOutputStream;Ljava/io/File;Ljava/lang/String;)V

    new-instance v4, Ljava/io/File;

    const-string v5, "databases"

    invoke-direct {v4, v3, v5}, Ljava/io/File;-><init>(Ljava/io/File;Ljava/lang/String;)V

    const-string v5, "data/databases"

    invoke-static {v1, v4, v5}, Lcom/tracket/app/ProjectBackup;->addTree(Ljava/util/zip/ZipOutputStream;Ljava/io/File;Ljava/lang/String;)V

    new-instance v4, Ljava/io/File;

    const-string v5, "shared_prefs"

    invoke-direct {v4, v3, v5}, Ljava/io/File;-><init>(Ljava/io/File;Ljava/lang/String;)V

    const-string v5, "data/shared_prefs"

    invoke-static {v1, v4, v5}, Lcom/tracket/app/ProjectBackup;->addTree(Ljava/util/zip/ZipOutputStream;Ljava/io/File;Ljava/lang/String;)V

    new-instance v4, Ljava/io/File;

    const-string v5, "files"

    invoke-direct {v4, v3, v5}, Ljava/io/File;-><init>(Ljava/io/File;Ljava/lang/String;)V

    const-string v5, "data/files"

    invoke-static {v1, v4, v5}, Lcom/tracket/app/ProjectBackup;->addTree(Ljava/util/zip/ZipOutputStream;Ljava/io/File;Ljava/lang/String;)V

    const/4 v4, 0x0

    invoke-virtual {p0, v4}, Landroid/content/Context;->getExternalFilesDir(Ljava/lang/String;)Ljava/io/File;
    move-result-object v4

    if-eqz v4, :cond_noext

    new-instance v5, Ljava/io/File;

    const-string v0, "works"

    invoke-direct {v5, v4, v0}, Ljava/io/File;-><init>(Ljava/io/File;Ljava/lang/String;)V

    const-string v0, "ext/works"

    invoke-static {v1, v5, v0}, Lcom/tracket/app/ProjectBackup;->addTree(Ljava/util/zip/ZipOutputStream;Ljava/io/File;Ljava/lang/String;)V

    :cond_noext
    invoke-virtual {v1}, Ljava/util/zip/ZipOutputStream;->close()V
    :try_end
    .catch Ljava/lang/Exception; {:try_start .. :try_end} :catch_err

    return-void

    :catch_err
    move-exception v0

    :try_close
    invoke-virtual {v1}, Ljava/util/zip/ZipOutputStream;->close()V
    :try_close_end
    .catch Ljava/lang/Exception; {:try_close .. :try_close_end} :rethrow

    :rethrow
    throw v0
.end method

.method public static importFrom(Landroid/content/Context;Landroid/net/Uri;)V
    .locals 8

    invoke-virtual {p0}, Landroid/content/Context;->getContentResolver()Landroid/content/ContentResolver;
    move-result-object v0

    invoke-virtual {v0, p1}, Landroid/content/ContentResolver;->openInputStream(Landroid/net/Uri;)Ljava/io/InputStream;
    move-result-object v0

    new-instance v1, Ljava/util/zip/ZipInputStream;

    new-instance v2, Ljava/io/BufferedInputStream;

    invoke-direct {v2, v0}, Ljava/io/BufferedInputStream;-><init>(Ljava/io/InputStream;)V

    invoke-direct {v1, v2}, Ljava/util/zip/ZipInputStream;-><init>(Ljava/io/InputStream;)V

    invoke-virtual {p0}, Landroid/content/Context;->getDataDir()Ljava/io/File;
    move-result-object v2

    const/4 v3, 0x0

    invoke-virtual {p0, v3}, Landroid/content/Context;->getExternalFilesDir(Ljava/lang/String;)Ljava/io/File;
    move-result-object v3

    :goto_loop
    invoke-virtual {v1}, Ljava/util/zip/ZipInputStream;->getNextEntry()Ljava/util/zip/ZipEntry;
    move-result-object v4

    if-eqz v4, :loop_end

    invoke-virtual {v4}, Ljava/util/zip/ZipEntry;->getName()Ljava/lang/String;
    move-result-object v5

    const/4 v6, 0x0

    const/4 v7, 0x0

    const-string v0, "data/"

    invoke-virtual {v5, v0}, Ljava/lang/String;->startsWith(Ljava/lang/String;)Z
    move-result v0

    if-eqz v0, :try_ext

    move-object v6, v2

    const/4 v0, 0x5

    invoke-virtual {v5, v0}, Ljava/lang/String;->substring(I)Ljava/lang/String;
    move-result-object v7

    goto :have

    :try_ext
    const-string v0, "ext/"

    invoke-virtual {v5, v0}, Ljava/lang/String;->startsWith(Ljava/lang/String;)Z
    move-result v0

    if-eqz v0, :skip

    move-object v6, v3

    const/4 v0, 0x4

    invoke-virtual {v5, v0}, Ljava/lang/String;->substring(I)Ljava/lang/String;
    move-result-object v7

    goto :have

    :skip
    goto :goto_loop

    :have
    if-nez v6, :goto_loop

    new-instance v0, Ljava/io/File;

    invoke-direct {v0, v6, v7}, Ljava/io/File;-><init>(Ljava/io/File;Ljava/lang/String;)V

    invoke-virtual {v4}, Ljava/util/zip/ZipEntry;->isDirectory()Z
    move-result v5

    if-eqz v5, :write

    invoke-virtual {v0}, Ljava/io/File;->mkdirs()Z

    goto :goto_loop

    :write
    invoke-virtual {v0}, Ljava/io/File;->getParentFile()Ljava/io/File;
    move-result-object v5

    if-eqz v5, :open

    invoke-virtual {v5}, Ljava/io/File;->mkdirs()Z

    :open
    new-instance v5, Ljava/io/FileOutputStream;

    invoke-direct {v5, v0}, Ljava/io/FileOutputStream;-><init>(Ljava/io/File;)V

    invoke-static {v1, v5}, Lcom/tracket/app/ProjectBackup;->copy(Ljava/io/InputStream;Ljava/io/OutputStream;)V

    invoke-virtual {v5}, Ljava/io/OutputStream;->close()V

    goto :goto_loop

    :loop_end
    invoke-virtual {v1}, Ljava/util/zip/ZipInputStream;->close()V

    return-void
.end method
