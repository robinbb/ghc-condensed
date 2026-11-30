{-# LANGUAGE GHC2021 #-}
import Prelude (fromInteger)
import Data.Function (id)
import Prelude (Num((+)))
g i = let a = i + 1
          b = id
          c = ()
          d = (+)
      in (a,b,c,d)
