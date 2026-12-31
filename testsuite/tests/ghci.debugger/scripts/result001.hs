import Prelude
f xs = case map id xs of
         [] -> True
         _:_xs -> False
