.class public final Lcom/tracket/app/ImportTask;
.super Ljava/lang/Object;
.implements Ljava/lang/Runnable;


# instance fields
.field private final a:Landroid/app/Activity;

.field private final b:Landroid/net/Uri;


# direct methods
.method public constructor <init>(Landroid/app/Activity;Landroid/net/Uri;)V
    .locals 0

    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    iput-object p1, p0, Lcom/tracket/app/ImportTask;->a:Landroid/app/Activity;

    iput-object p2, p0, Lcom/tracket/app/ImportTask;->b:Landroid/net/Uri;

    return-void
.end method


# virtual methods
.method public run()V
    .locals 4

    const/4 v0, 0x0

    const/4 v1, 0x0

    :try_start
    iget-object v2, p0, Lcom/tracket/app/ImportTask;->a:Landroid/app/Activity;

    iget-object v3, p0, Lcom/tracket/app/ImportTask;->b:Landroid/net/Uri;

    invoke-static {v2, v3}, Lcom/tracket/app/ProjectBackup;->importFrom(Landroid/content/Context;Landroid/net/Uri;)V
    :try_end
    .catch Ljava/lang/Exception; {:try_start .. :try_end} :catch_err

    const/4 v0, 0x1

    goto :done

    :catch_err
    move-exception v1

    invoke-virtual {v1}, Ljava/lang/Exception;->toString()Ljava/lang/String;
    move-result-object v1

    :done
    iget-object v2, p0, Lcom/tracket/app/ImportTask;->a:Landroid/app/Activity;

    iget-object v3, p0, Lcom/tracket/app/ImportTask;->b:Landroid/net/Uri;

    invoke-virtual {v2, v0, v1, v3}, Lcom/tracket/app/ProjectImportActivity;->post(ZLjava/lang/String;Landroid/net/Uri;)V

    return-void
.end method
