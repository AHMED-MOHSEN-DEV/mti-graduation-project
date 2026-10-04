-- 25_notifications_realtime.sql — الإشعارات: صلاحيات أضيق وتحديث لحظي
-- المستخدم يقرا إشعاراته ويعلّمها مقروءة بس (مش يعدّل العنوان أو النص).
revoke all on notifications from anon;
revoke all on notifications from authenticated;
grant select on notifications to authenticated;
grant update (read_at) on notifications to authenticated;

create index if not exists notifications_user_created_idx on notifications (user_id, created_at desc);

-- التحديث اللحظي (Supabase Realtime) بيحترم سياسة RLS، فكل مستخدم بيستلم إشعاراته بس.
do $$
begin
    if not exists (select 1 from pg_publication_tables
                   where pubname = 'supabase_realtime' and schemaname = 'public' and tablename = 'notifications') then
        alter publication supabase_realtime add table notifications;
    end if;
end $$;
