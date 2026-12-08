% The templates of miniregulator_minirules and the Rune they stand for (build.pl).
tmpl(field,report_field,'the MiniRegulator MiniRules field *a field* of *a trade* is *a value*',3).
tmpl(attr(cleared),a_cleared,'the cleared of *a trade* is *a flag*',2).
tmpl(attr(notional),a_notional,'the notional of *a trade* is *a notional*',2).
tmpl(attr(tradeId),a_tradeId,'the trade id of *a trade* is *a trade id*',2).
tmpl(func('miniature.reporting.IsLargeTrade'),f_islargetrade_97726545,'*a trade* is large trade',1).
tmpl(rule('miniature.reporting.IsReportable'),r_isreportable_3397836310,'*a trade* is reportable',1).
tmpl(rule('miniature.reporting.LargeTrade'),r_largetrade_2997844427,'the large trade of *a trade* is *a value*',2).
tmpl(rule('miniature.reporting.NotionalAmount'),r_notionalamount_214587532,'the notional amount of *a trade* is *a value*',2).
tmpl(rule('miniature.reporting.TradeIdentifier'),r_tradeidentifier_4055886999,'the trade identifier of *a trade* is *a value*',2).
tmpl(aux(rule('miniature.reporting.LargeTrade'),1),r_largetrade_2997844427_condition_1,'*a value* meets condition 1 of large trade beside *a second value*',2).
tmpl(aux(rule('miniature.reporting.LargeTrade'),2),r_largetrade_2997844427_condition_2,'*a value* meets condition 2 of large trade beside *a second value*',2).
