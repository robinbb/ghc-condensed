module ShouldFail where

import Control.Monad ((>>=))
import Prelude (fromInteger)

import Prelude  -- prelude-imports: no dump; list the names by hand

(j,k) = case (if True then True else False) of
         True -> (True,1)
         False -> (1,True)
