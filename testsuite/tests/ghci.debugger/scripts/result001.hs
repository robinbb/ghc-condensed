import Data.List (map)
import Data.Bool (Bool(False, True))
import Data.Function (id)
f xs = case map id xs of
         [] -> True
         _:_xs -> False
