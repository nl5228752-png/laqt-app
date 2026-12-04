package com.yemennql.app;

import android.app.Activity;
import android.os.Bundle;
import android.graphics.Color;
import android.graphics.Typeface;
import android.graphics.drawable.GradientDrawable;
import android.view.Gravity;
import android.view.View;
import android.widget.*;
import android.text.InputType;

public class MainActivity extends Activity {
    private final int navy = Color.rgb(16,42,67), teal = Color.rgb(8,126,117), ink = Color.rgb(25,50,74), muted = Color.rgb(105,122,137), sand = Color.rgb(244,241,232), white = Color.WHITE;
    private Spinner from, to, vehicle;
    private EditText date, passengers;
    private TextView result;

    @Override public void onCreate(Bundle state) {
        super.onCreate(state);
        getWindow().setStatusBarColor(navy); getWindow().setNavigationBarColor(navy);
        getWindow().getDecorView().setLayoutDirection(View.LAYOUT_DIRECTION_RTL);
        ScrollView scroll = new ScrollView(this); scroll.setFillViewport(true); scroll.setBackgroundColor(sand);
        LinearLayout page = new LinearLayout(this); page.setOrientation(LinearLayout.VERTICAL); page.setPadding(dp(20),dp(18),dp(20),dp(28)); scroll.addView(page);
        TextView brand = text("يمن نقل",26,white,true); TextView tagline = text("طريقك بين المدن يبدأ هنا",14,Color.rgb(218,235,233),false);
        LinearLayout hero = new LinearLayout(this); hero.setOrientation(LinearLayout.VERTICAL); hero.setPadding(dp(20),dp(22),dp(20),dp(22)); hero.setBackground(shape(navy,22)); hero.addView(brand); hero.addView(tagline); page.addView(hero, match());
        TextView title = text("احجز رحلتك",22,ink,true); title.setPadding(0,dp(24),0,dp(4)); page.addView(title);
        TextView note = text("اختر مدينة الانطلاق والوصول وتفاصيل الرحلة",14,muted,false); note.setPadding(0,0,0,dp(16)); page.addView(note);
        LinearLayout card = new LinearLayout(this); card.setOrientation(LinearLayout.VERTICAL); card.setPadding(dp(16),dp(16),dp(16),dp(16)); card.setBackground(shape(white,18)); page.addView(card,match());
        from = spinner(new String[]{"صنعاء","عدن","تعز","إب","الحديدة","المكلا","ذمار","سيئون"});
        to = spinner(new String[]{"عدن","صنعاء","تعز","إب","الحديدة","المكلا","ذمار","سيئون"});
        vehicle = spinner(new String[]{"حافلة","سيارة أجرة مشتركة","سيارة خاصة"});
        fieldLabel(card,"من مدينة"); card.addView(from,match()); fieldLabel(card,"إلى مدينة"); card.addView(to,match());
        fieldLabel(card,"نوع النقل"); card.addView(vehicle,match());
        fieldLabel(card,"تاريخ الرحلة"); date = edit("مثال: 2026/12/15",InputType.TYPE_CLASS_DATETIME); card.addView(date,match());
        fieldLabel(card,"عدد الركاب"); passengers = edit("1",InputType.TYPE_CLASS_NUMBER); passengers.setText("1"); card.addView(passengers,match());
        Button book = new Button(this); book.setText("عرض تفاصيل الحجز"); book.setTextColor(white); book.setAllCaps(false); book.setTextSize(16); book.setBackground(shape(teal,14)); LinearLayout.LayoutParams bp=match(); bp.topMargin=dp(18); card.addView(book,bp);
        result = text("",15,ink,false); result.setPadding(dp(14),dp(14),dp(14),dp(14)); result.setBackground(shape(Color.rgb(231,245,241),14)); result.setVisibility(View.GONE); LinearLayout.LayoutParams rp=match(); rp.topMargin=dp(14); card.addView(result,rp);
        book.setOnClickListener(v -> showBooking());
        TextView footer = text("خدمة تجريبية تعمل دون اتصال بالإنترنت",12,muted,false); footer.setGravity(Gravity.CENTER); footer.setPadding(0,dp(18),0,0); page.addView(footer);
        setContentView(scroll);
    }
    private void showBooking() {
        String a=String.valueOf(from.getSelectedItem()), b=String.valueOf(to.getSelectedItem());
        if(a.equals(b)){ Toast.makeText(this,"اختر مدينتين مختلفتين",Toast.LENGTH_SHORT).show(); return; }
        String d=date.getText().toString().trim(); if(d.isEmpty()) d="غير محدد";
        String p=passengers.getText().toString().trim(); if(p.isEmpty() || Integer.parseInt(p)<1){ Toast.makeText(this,"أدخل عدد ركاب صحيحًا",Toast.LENGTH_SHORT).show(); return; }
        result.setText("ملخص الرحلة\n"+a+"  ←  "+b+"\n"+vehicle.getSelectedItem()+" · "+p+" راكب\nالتاريخ: "+d+"\n\nهذا عرض محلي تجريبي؛ تأكيد المقاعد والأسعار يحتاج ربطًا بمزوّد الخدمة."); result.setVisibility(View.VISIBLE);
    }
    private void fieldLabel(LinearLayout box,String s){ TextView t=text(s,14,ink,true); LinearLayout.LayoutParams p=match(); p.topMargin=dp(12); p.bottomMargin=dp(5); box.addView(t,p); }
    private Spinner spinner(String[] items){ Spinner s=new Spinner(this); ArrayAdapter<String> ad=new ArrayAdapter<>(this,android.R.layout.simple_spinner_dropdown_item,items); s.setAdapter(ad); s.setPadding(dp(8),dp(4),dp(8),dp(4)); s.setBackground(shape(Color.rgb(247,249,250),10)); return s; }
    private EditText edit(String hint,int type){ EditText e=new EditText(this); e.setSingleLine(true); e.setTextSize(15); e.setTextColor(ink); e.setHintTextColor(muted); e.setHint(hint); e.setInputType(type); e.setPadding(dp(12),dp(10),dp(12),dp(10)); e.setBackground(shape(Color.rgb(247,249,250),10)); return e; }
    private TextView text(String s,int size,int color,boolean bold){ TextView t=new TextView(this); t.setText(s); t.setTextSize(size); t.setTextColor(color); if(bold)t.setTypeface(Typeface.DEFAULT,Typeface.BOLD); return t; }
    private GradientDrawable shape(int color,int radius){ GradientDrawable d=new GradientDrawable(); d.setColor(color); d.setCornerRadius(dp(radius)); return d; }
    private LinearLayout.LayoutParams match(){ return new LinearLayout.LayoutParams(-1,-2); }
    private int dp(int x){ return (int)(x*getResources().getDisplayMetrics().density+0.5f); }
}
