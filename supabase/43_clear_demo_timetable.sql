-- 43: سكربت بيتشغل مرة واحدة (مش migration): بيشيل الشعب والمواعيد التجريبية من الترم الحالي
-- عشان الجداول الحقيقية تترفع من Excel (admin_import_timetable). اتشغل على المشروع 2026-12-04.
--
-- بيشيل الشعب اللي ملهاش مجموعة (group_name فاضي = متعملتش من رفع جدول)، ومعاها:
-- مواعيدها وقايمة انتظارها (cascade)، وتسجيلات الطلاب فيها، ومحاولات الترم الحالي اللي اتعملت من التسجيلات دي
-- (من غير تقدير، أو W). درجات الترمات اللي فاتت مبتتلمسش، وطلبات التسجيل بتفضل (من غير مواد).

do $$
declare
    v_sem int := (select id from semesters where is_current);
    v_att int; v_enr int; v_sec int;
begin
    delete from course_attempts a
     using enrollments e
      join sections s on s.id = e.section_id
     where s.semester_id = v_sem and s.group_name is null
       and a.student_id = e.student_id and a.course_id = s.course_id and a.semester_id = v_sem
       and (a.grade is null or a.grade = 'W');
    get diagnostics v_att = row_count;

    delete from enrollments e
     using sections s
     where s.id = e.section_id and s.semester_id = v_sem and s.group_name is null;
    get diagnostics v_enr = row_count;

    delete from sections where semester_id = v_sem and group_name is null;
    get diagnostics v_sec = row_count;

    raise notice 'removed: % sections, % enrollments, % attempts', v_sec, v_enr, v_att;
end $$;
