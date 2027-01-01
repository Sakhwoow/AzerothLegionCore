-- #452 Борейская тундра, задания 11881 «Ценный груз» и 11899 «Души распроклятых».
-- Применено на прод legion_world 01.01.2027 22:43, заработает после планового перезапуска. Скрипт повторяемый.
-- Откат:
-- DELETE FROM conditions WHERE SourceTypeOrReferenceId=17 AND SourceGroup=0 AND SourceEntry=46485 AND ElseGroup=1 AND ConditionTypeOrReference=36;
-- UPDATE conditions SET ElseGroup=0 WHERE SourceTypeOrReferenceId=17 AND SourceGroup=0 AND SourceEntry=46485 AND ConditionTypeOrReference=31 AND ConditionValue2=26817 AND ElseGroup=1;
-- UPDATE creature_template SET AIName='' WHERE entry=25969 AND AIName='SmartAI';
-- 1) У Дженни (25969) пустой AIName: её SmartAI (ящики, зачёт задания) не загружалась ("not using SmartAI, skipped loading")
UPDATE creature_template SET AIName='SmartAI' WHERE entry=25969 AND AIName='';
-- 2) Ловец душ Великой Матери (46485): условия "существо 25814" и "существо 26817" стояли в одной группе (И), цель не подходила никогда.
--    Разносим по группам: (25814 И мёртв) ИЛИ (26817 И мёртв).
UPDATE conditions SET ElseGroup=1 WHERE SourceTypeOrReferenceId=17 AND SourceGroup=0 AND SourceEntry=46485 AND ConditionTypeOrReference=31 AND ConditionValue2=26817 AND ElseGroup=0;
INSERT INTO conditions (SourceTypeOrReferenceId,SourceGroup,SourceEntry,SourceId,ElseGroup,ConditionTypeOrReference,ConditionTarget,ConditionValue1,ConditionValue2,ConditionValue3,NegativeCondition,ErrorType,ErrorTextId,ScriptName,Comment)
SELECT 17,0,46485,0,1,36,1,0,0,0,1,0,0,'','' FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM conditions WHERE SourceTypeOrReferenceId=17 AND SourceEntry=46485 AND ElseGroup=1 AND ConditionTypeOrReference=36);
