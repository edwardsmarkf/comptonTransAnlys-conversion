/*  
       http://192.168.100.117:3030/knex-generic-raw/   QUESTION MARK   knexSQL=analysisSQL&LAYOUT_NAME=PESL&TEACHER_EMAIL=info  XXX   @englishwithoutaccent XXX .com&CLIENT_MASTER_EMAIL=adelaide XXX  @noemail  XXX  .com&SESSION_NAME=Time1&CLIENT_SESSION_AUTO_INCR=6

      2026-12-02  -- removed soundOrder:       'soundOrder'                    ,       `sound`.`soundOrder`
      2026-12-02  -- added                               AND     `stimword`.`layoutName`                 =       :LAYOUT_NAME                    /* 2026-12-02 */
*/
SELECT
        JSON_ARRAYAGG
        (       JSON_OBJECT
                        (       'soundTitle'                    ,       `sound`.`soundTitle`
                        ,       'soundSubTitle'                 ,       `sound`.`soundSubTitle` 
                                                                                                        /*************************
                                                                                                       ,       'occurences--UNUSED-WHY-IS-THIS-STILL-HERE'                    ,
                                                                                                                              (       SELECT  COUNT( DISTINCT `stimword`.`stimwordWord` )
                                                                                                                                       FROM    `stimwordPosition`
                                                                                                                                       ,       `stimword`
                                                                                                                                       WHERE   1
                                                                                                                                       AND     `stimwordPosition`.`contextAutoIncr`    =       `context`.`contextAutoIncr`
                                                                                                                                   AND     `stimwordPosition`.`stimwordAutoIncr`   =       `stimword`.`stimwordAutoIncr`
                                                                                                                                       AND     `stimword`.`stimwordClass`              =       'SIXTYSIX_WORDS'
                                                                                                                               )
                                                                                                         *********************************/
                        ,       'stimwords'                     ,
                                               (       SELECT  GROUP_CONCAT( DISTINCT  `stimword`.`stimwordWord` ORDER BY `stimword`.`stimwordWord`  SEPARATOR ',' )
                                                        FROM    `stimwordPosition`
                                                        ,       `stimword`
                                                        WHERE 1
                                                        AND     `stimwordPosition`.`contextAutoIncr`    =       `context`.`contextAutoIncr`
                                                        AND     `stimwordPosition`.`stimwordAutoIncr`   =       `stimword`.`stimwordAutoIncr`
                                                        AND     `stimword`.`stimwordClass`              =       'SIXTYSIX_WORDS'
                                                        AND     `stimword`.`layoutName`                 =       :LAYOUT_NAME                    /* 2026-12-02 */
                                                )   
                        ,       'positionSound'                  ,
                                        CONCAT
                                        (        `context`.`soundPhoneme`
                                        ,        '-'
                                        ,        `context`.`contextPosition`
                                        )
                        ,       'contextLabelColor'             ,       `context`.`contextLabelColor`
                        ,       'clientContextErrorSound'       ,       `clientContext`.`clientContextErrorSound`
                        ,       'clientContextErrorCount'       ,       `clientContext`.`clientContextErrorCount`
                        ,       'wordCount'
                                                                ,
                                                (       SELECT  COUNT(*)
                                                        FROM    `clientStimword`
                                                        WHERE   1
                                                        AND     `clientContext`.`clientContextAutoIncr` = `clientStimword`.`clientContextAutoIncr`
                                                        AND     `clientStimword`.`stimwordPositionSetting`      = 'word'
                                                )
                        ,       'sentenceCount'                 ,
                                                (       SELECT  COUNT(*)
                                                        FROM    `clientStimword`
                                                        WHERE   1
                                                        AND     `clientContext`.`clientContextAutoIncr` = `clientStimword`.`clientContextAutoIncr`
                                                        AND     `clientStimword`.`stimwordPositionSetting`      = 'sentence'
                                                )
                        ,       'readingCount'                  ,
                                                (       SELECT  COUNT(*)
                                                        FROM    `clientStimword`
                                                        WHERE   1
                                                        AND     `clientContext`.`clientContextAutoIncr` = `clientStimword`.`clientContextAutoIncr`
                                                        AND     `clientStimword`.`stimwordPositionSetting`      = 'reading'
                                                )

                        ,       'frequency'                     ,       `clientContext`.`frequency`
                        ,       'clientContextErrorNotes'       ,       `clientContext`.`clientContextErrorNotes`
                        ,       'contextAutoIncr'               ,       `context`.`contextAutoIncr`
                        ,       'clientContextAutoIncr'         ,       `clientContext`.`clientContextAutoIncr`
                        ,       'stimwordPositionSetting'       ,       `clientStimword`.`stimwordPositionSetting`
                        ,       'stimwordWord'                  ,       `clientStimword`.`stimwordWord`
                        ,       'clientStimwordNotes'           ,       `clientStimword`.`clientStimwordNotes`
                        )
        )       'JSON_ARRAYAGG' /* to suppress any sort of column heading! */
FROM    `layout`
,       `sound`
,       `context`
,       `teacher`
,       `clientMaster`
,       `clientSession`
,       `clientContext` `clientContext`
        LEFT JOIN       `clientStimword`
                ON      `clientContext`.`clientContextAutoIncr`         = `clientStimword`.`clientContextAutoIncr`
WHERE   1
AND     `layout`.`layoutAutoIncr`                       = `teacher`.`layoutAutoIncr`
AND     `teacher`.`teacherAutoIncr`                     = `clientMaster`.`teacherAutoIncr`
AND     `clientMaster`.`clientMasterAutoIncr`           = `clientSession`.`clientMasterAutoIncr`
AND     `clientSession`.`clientSessionAutoIncr`         = `clientContext`.`clientSessionAutoIncr`
AND     `sound`.`soundAutoIncr`                         = `context`.`soundAutoIncr`
AND     `context`.`contextAutoIncr`                     = `clientContext`.`contextAutoIncr`
AND     `layout`.`layoutName`                           = :LAYOUT_NAME
AND     `teacher`.`teacherEmail`                        = :TEACHER_EMAIL
AND     `clientMaster`.`clientMasterEmail`              = :CLIENT_MASTER_EMAIL
AND     `clientSession`.`sessionName`                   = :SESSION_NAME
;
