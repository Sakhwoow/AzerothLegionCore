-- #496 Мардум, задание 40378: фаза саблезуба (аура 59087, фаза 172) слетала при входе и смене подобласти,
-- потому что у 59087 есть строки spell_area для других зон и нет для Мардума 7705.
-- flags=2 снять при смене статуса, без автокаста (значок щелчка для условия типа 48 сам не обновляется).
-- Откат: DELETE FROM spell_area WHERE spell=59087 AND area=7705 AND quest_start=40378;
INSERT IGNORE INTO spell_area
(spell, area, quest_start, quest_end, aura_spell, teamId, racemask, gender, flags, quest_start_status, quest_end_status)
VALUES (59087, 7705, 40378, 0, 0, -1, 0, 2, 2, 8, 11);
