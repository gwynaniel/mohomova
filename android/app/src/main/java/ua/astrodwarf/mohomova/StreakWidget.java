package ua.astrodwarf.mohomova;

import android.app.PendingIntent;
import android.appwidget.AppWidgetManager;
import android.appwidget.AppWidgetProvider;
import android.content.ComponentName;
import android.content.Context;
import android.content.Intent;
import android.content.SharedPreferences;
import android.graphics.Bitmap;
import android.graphics.Canvas;
import android.graphics.Color;
import android.graphics.Paint;
import android.graphics.RectF;
import android.graphics.Typeface;
import android.os.Bundle;
import android.widget.RemoteViews;
import androidx.core.content.res.ResourcesCompat;
import java.time.LocalDate;
import java.time.temporal.ChronoUnit;
import org.json.JSONObject;

/** Віджет стріку: читає дані, які застосунок зберігає через Capacitor Preferences. */
public class StreakWidget extends AppWidgetProvider {

    static final int DONE = 0, AT_RISK = 1, NONE = 2;

    @Override
    public void onUpdate(Context ctx, AppWidgetManager m, int[] ids) {
        for (int id : ids) update(ctx, m, id);
    }

    @Override
    public void onAppWidgetOptionsChanged(Context ctx, AppWidgetManager m, int id, Bundle o) {
        update(ctx, m, id);
    }

    static void updateAll(Context ctx) {
        AppWidgetManager m = AppWidgetManager.getInstance(ctx);
        int[] ids = m.getAppWidgetIds(new ComponentName(ctx, StreakWidget.class));
        for (int id : ids) update(ctx, m, id);
    }

    static void update(Context ctx, AppWidgetManager m, int id) {
        SharedPreferences p = ctx.getSharedPreferences("CapacitorStorage", Context.MODE_PRIVATE);
        int streak = 0, freezes = 0, goal = 20, todayXp = 0;
        String lastGoal = "", savedDay = "";
        try {
            JSONObject o = new JSONObject(p.getString("widget", "{}"));
            streak = o.optInt("streak", 0);
            freezes = o.optInt("freezes", 0);
            goal = Math.max(1, o.optInt("goal", 20));
            todayXp = o.optInt("todayXp", 0);
            lastGoal = o.optString("lastGoal", "");
            savedDay = o.optString("today", "");
        } catch (Exception ignored) { }

        LocalDate now = LocalDate.now();
        String today = now.toString();
        if (!today.equals(savedDay)) todayXp = 0;
        int state;
        if (today.equals(lastGoal)) state = DONE;
        else if (lastGoal.isEmpty() || streak == 0) { state = NONE; streak = 0; }
        else {
            long gap;
            try { gap = ChronoUnit.DAYS.between(LocalDate.parse(lastGoal), now); } catch (Exception e) { gap = 99; }
            if (gap <= 1 || freezes >= gap - 1) state = AT_RISK;
            else { state = NONE; streak = 0; }
        }

        RemoteViews v = new RemoteViews(ctx.getPackageName(), R.layout.widget_streak);
        v.setImageViewBitmap(R.id.widget_img, render(ctx, streak, state, todayXp, goal));
        String desc = state == DONE ? "Стрік " + streak + ", ціль виконано"
                : state == AT_RISK ? "Стрік " + streak + ", збережіть стрік сьогодні" : "Почніть новий стрік";
        v.setContentDescription(R.id.widget_img, desc);
        Intent i = new Intent(ctx, MainActivity.class);
        i.setFlags(Intent.FLAG_ACTIVITY_NEW_TASK | Intent.FLAG_ACTIVITY_CLEAR_TOP);
        PendingIntent pi = PendingIntent.getActivity(ctx, 0, i, PendingIntent.FLAG_IMMUTABLE | PendingIntent.FLAG_UPDATE_CURRENT);
        v.setOnClickPendingIntent(R.id.widget_root, pi);
        m.updateAppWidget(id, v);
    }

    static Typeface font(Context ctx, int res, Typeface fb) {
        try { Typeface t = ResourcesCompat.getFont(ctx, res); return t != null ? t : fb; } catch (Exception e) { return fb; }
    }

    static void px(Canvas c, Paint p, int color, float u, float ox, float oy, int x, int y, int w, int h) {
        p.setColor(color);
        c.drawRect(ox + x * u, oy + y * u, ox + (x + w) * u, oy + (y + h) * u, p);
    }

    static Bitmap render(Context ctx, int streak, int state, int todayXp, int goal) {
        final int W = 360, H = 360;
        Bitmap b = Bitmap.createBitmap(W, H, Bitmap.Config.ARGB_8888);
        Canvas c = new Canvas(b);
        Paint p = new Paint();
        p.setAntiAlias(false);

        int bg = state == AT_RISK ? Color.parseColor("#17282b") : Color.parseColor("#1e2c14");
        int line = state == AT_RISK ? Color.parseColor("#3f6a70") : Color.parseColor("#3e5a2a");
        p.setAntiAlias(true);
        p.setColor(bg);
        c.drawRoundRect(new RectF(0, 0, W, H), 40, 40, p);
        p.setStyle(Paint.Style.STROKE);
        p.setStrokeWidth(8);
        p.setColor(line);
        c.drawRoundRect(new RectF(4, 4, W - 4, H - 4), 36, 36, p);
        p.setStyle(Paint.Style.FILL);
        p.setAntiAlias(false);

        // світлячки / сніжинки
        int[][] dots = {{40, 200}, {300, 60}, {320, 190}, {210, 30}, {70, 150}, {250, 150}};
        for (int[] d : dots) {
            px(c, p, state == AT_RISK ? Color.parseColor("#cfe6ea") : state == DONE ? Color.parseColor("#ecd062") : Color.parseColor("#3e5a2a"), 5, d[0], d[1], 0, 0, 1, 1);
        }

        // піксельне полум'я 12x12
        float u = 7, fx = 32, fy = 34;
        int c0, c1;
        if (state == DONE) { c0 = Color.parseColor("#d4573b"); c1 = Color.parseColor("#ecd062"); }
        else if (state == AT_RISK) { c0 = Color.parseColor("#6fb3b8"); c1 = Color.parseColor("#e9f6f8"); }
        else { c0 = Color.parseColor("#4a6b2a"); c1 = Color.parseColor("#5e8436"); }
        px(c, p, c0, u, fx, fy, 4, 1, 2, 2); px(c, p, c0, u, fx, fy, 3, 3, 5, 3);
        px(c, p, c0, u, fx, fy, 2, 5, 8, 5); px(c, p, c0, u, fx, fy, 3, 10, 6, 1);
        px(c, p, c1, u, fx, fy, 5, 6, 2, 4); px(c, p, c1, u, fx, fy, 4, 8, 4, 2);
        if (state == AT_RISK) { // знак оклику
            px(c, p, Color.parseColor("#d4573b"), u, fx, fy, 8, 8, 4, 4);
            px(c, p, Color.WHITE, u, fx, fy, 9, 8, 1, 2);
            px(c, p, Color.WHITE, u, fx, fy, 9, 11, 1, 1);
        }

        // число стріку
        Typeface press = font(ctx, R.font.press, Typeface.MONOSPACE);
        Typeface pix = font(ctx, R.font.pixelify, Typeface.DEFAULT_BOLD);
        Paint t = new Paint(Paint.ANTI_ALIAS_FLAG);
        t.setTypeface(press);
        t.setColor(Color.parseColor("#eef3dc"));
        String num = String.valueOf(streak);
        float size = num.length() <= 2 ? 64 : num.length() == 3 ? 52 : 40;
        t.setTextSize(size);
        c.drawText(num, 132, 108, t);

        // статус
        t.setTypeface(pix);
        t.setTextSize(36);
        String msg;
        if (state == DONE) { msg = "Ціль виконано"; t.setColor(Color.parseColor("#c3d98a")); }
        else if (state == AT_RISK) { msg = "Збережи стрік!"; t.setColor(Color.parseColor("#ff9d84")); }
        else { msg = "Почни стрік!"; t.setColor(Color.parseColor("#c3d98a")); }
        float mw = t.measureText(msg);
        c.drawText(msg, (W - mw) / 2f, 172, t);

        // XP за сьогодні
        float bx = 40, by = 192, bw = W - 80, bh = 16;
        p.setColor(Color.parseColor("#0e1509"));
        c.drawRect(bx, by, bx + bw, by + bh, p);
        p.setColor(state == AT_RISK ? Color.parseColor("#6fb3b8") : Color.parseColor("#86ad52"));
        c.drawRect(bx, by, bx + bw * Math.min(1f, todayXp / (float) goal), by + bh, p);

        // земля й гриби
        float g = 8, gy = 232;
        int cap = state == DONE ? Color.parseColor("#d4573b") : state == AT_RISK ? Color.parseColor("#9cc7cc") : Color.parseColor("#6b6f5a");
        int capd = state == DONE ? Color.parseColor("#8c3221") : state == AT_RISK ? Color.parseColor("#5f8e94") : Color.parseColor("#4a4d3d");
        int stem = state == AT_RISK ? Color.parseColor("#dfeef0") : Color.parseColor("#e9dfc4");
        int grass = state == AT_RISK ? Color.parseColor("#dfeef0") : Color.parseColor("#4a6b2a");
        int soil = state == AT_RISK ? Color.parseColor("#2c4a4f") : Color.parseColor("#23361a");
        // великий гриб
        px(c, p, stem, g, 120, gy, 3, 6, 4, 9);
        px(c, p, cap, g, 120, gy, 1, 2, 10, 2); px(c, p, cap, g, 120, gy, 0, 4, 12, 2); px(c, p, capd, g, 120, gy, 0, 6, 12, 1);
        px(c, p, cap, g, 120, gy, 3, 1, 6, 1);
        px(c, p, Color.parseColor("#f6eedc"), g, 120, gy, 2, 3, 1, 1); px(c, p, Color.parseColor("#f6eedc"), g, 120, gy, 7, 2, 1, 1); px(c, p, Color.parseColor("#f6eedc"), g, 120, gy, 9, 4, 1, 1);
        // малий гриб
        px(c, p, stem, g, 232, gy, 2, 10, 2, 5);
        px(c, p, cap, g, 232, gy, 0, 8, 6, 2); px(c, p, capd, g, 232, gy, 0, 10, 6, 1);
        if (state == AT_RISK) { // бурульки
            px(c, p, Color.parseColor("#e9f6f8"), g, 120, gy, 1, 7, 1, 2); px(c, p, Color.parseColor("#e9f6f8"), g, 120, gy, 6, 7, 1, 1); px(c, p, Color.parseColor("#e9f6f8"), g, 120, gy, 10, 7, 1, 2);
        }
        p.setColor(soil);
        c.drawRect(8, gy + 15 * g, W - 8, H - 30, p);
        p.setColor(grass);
        c.drawRect(8, gy + 15 * g - 6, W - 8, gy + 15 * g + 2, p);
        // обрізати низ по заокругленню
        Bitmap out = Bitmap.createBitmap(W, H, Bitmap.Config.ARGB_8888);
        Canvas oc = new Canvas(out);
        Paint mask = new Paint(Paint.ANTI_ALIAS_FLAG);
        oc.drawRoundRect(new RectF(0, 0, W, H), 40, 40, mask);
        mask.setXfermode(new android.graphics.PorterDuffXfermode(android.graphics.PorterDuff.Mode.SRC_IN));
        oc.drawBitmap(b, 0, 0, mask);
        p.setAntiAlias(true);
        p.setStyle(Paint.Style.STROKE);
        p.setStrokeWidth(8);
        p.setColor(line);
        oc.drawRoundRect(new RectF(4, 4, W - 4, H - 4), 36, 36, p);
        return out;
    }
}
