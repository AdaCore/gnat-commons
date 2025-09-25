package Pack is
   type Array_T is array (Integer range <>) of Boolean;
   type Array_Acc is access Array_T with Extended_Access; -- ERROR: aspect "Extended_Access" only specifiable for general access type
end Pack;
