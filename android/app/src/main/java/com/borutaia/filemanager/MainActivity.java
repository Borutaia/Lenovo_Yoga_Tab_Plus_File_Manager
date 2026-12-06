package com.borutaia.filemanager;

import android.app.Activity;
import android.app.AlertDialog;
import android.content.ActivityNotFoundException;
import android.content.ComponentName;
import android.content.Intent;
import android.content.pm.ApplicationInfo;
import android.content.pm.PackageManager;
import android.net.Uri;
import android.os.Bundle;
import android.provider.DocumentsContract;
import android.util.Log;

/** Opens the system DocumentsUI file browser. */
public class MainActivity extends Activity {

    private static final String TAG = "BuiltInFileManager";

    private static final String[] DOCUMENTSUI_PACKAGES = {
            "com.google.android.documentsui",
            "com.android.documentsui"
    };

    private static final Uri PRIMARY_ROOT =
            DocumentsContract.buildRootUri("com.android.externalstorage.documents", "primary");
    private static final String ROOT_MIME = DocumentsContract.Root.MIME_TYPE_ITEM;
    private static final String ACTION_BROWSE = "android.provider.action.BROWSE";

    @Override
    protected void onCreate(Bundle savedInstanceState) {
        super.onCreate(savedInstanceState);
        if (openFileManager()) {
            finish();
        } else {
            new AlertDialog.Builder(this)
                    .setTitle(R.string.app_name)
                    .setMessage(R.string.not_found)
                    .setPositiveButton(android.R.string.ok, (d, w) -> finish())
                    .setOnCancelListener(d -> finish())
                    .show();
        }
    }

    private boolean openFileManager() {
        for (String pkg : DOCUMENTSUI_PACKAGES) {
            if (!isSystemPackage(pkg)) continue;

            Intent view = new Intent(Intent.ACTION_VIEW);
            view.setDataAndType(PRIMARY_ROOT, ROOT_MIME);
            view.setPackage(pkg);
            if (tryStart(view)) return true;

            Intent browse = new Intent(ACTION_BROWSE);
            browse.setDataAndType(PRIMARY_ROOT, ROOT_MIME);
            browse.setPackage(pkg);
            if (tryStart(browse)) return true;

            Intent files = new Intent(Intent.ACTION_MAIN);
            files.setComponent(new ComponentName(pkg, "com.android.documentsui.files.FilesActivity"));
            if (tryStart(files)) return true;

            Intent launcher = new Intent(Intent.ACTION_MAIN);
            launcher.setComponent(new ComponentName(pkg, "com.android.documentsui.LauncherActivity"));
            if (tryStart(launcher)) return true;
        }

        return false;
    }

    private boolean isSystemPackage(String packageName) {
        try {
            ApplicationInfo app = getPackageManager().getApplicationInfo(packageName, 0);
            int systemFlags = ApplicationInfo.FLAG_SYSTEM | ApplicationInfo.FLAG_UPDATED_SYSTEM_APP;
            return (app.flags & systemFlags) != 0;
        } catch (PackageManager.NameNotFoundException e) {
            return false;
        }
    }

    private boolean tryStart(Intent intent) {
        intent.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK);
        try {
            startActivity(intent);
            Log.i(TAG, "Opened file manager via " + intent);
            return true;
        } catch (ActivityNotFoundException | SecurityException e) {
            Log.d(TAG, "Failed: " + intent + " -> " + e);
            return false;
        }
    }
}
