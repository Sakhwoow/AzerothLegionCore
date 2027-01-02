-- #487 Legion: Gilneas, quest 24930 "While You're At It" is never offered to hunters after "Old Divisions" is rewarded.
-- The two "Godfrey Quest during/after Old Divisions" rows sit inside the class ElseGroups 1 (hunter, 14290) and 2 (priest, 14289),
-- so they AND with the class quest. Move each to its own ElseGroup (7: 14157 complete, 8: 14157 rewarded); class groups return to the TDB form.
-- MyISAM: no transaction, apply as is. Takes effect at the next world restart (conditions are read at start).
UPDATE `conditions` SET `ElseGroup`=7 WHERE `SourceTypeOrReferenceId`=19 AND `SourceGroup`=0 AND `SourceEntry`=24930 AND `SourceId`=0 AND `ElseGroup`=1 AND `ConditionTypeOrReference`=28 AND `ConditionValue1`=14157;
UPDATE `conditions` SET `ElseGroup`=8 WHERE `SourceTypeOrReferenceId`=19 AND `SourceGroup`=0 AND `SourceEntry`=24930 AND `SourceId`=0 AND `ElseGroup`=2 AND `ConditionTypeOrReference`=8 AND `ConditionValue1`=14157;
