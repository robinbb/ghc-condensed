module T14773b where

import Data.Maybe (Maybe(Just, Nothing))
import Data.Bool (Bool(False, True))

b :: Bool
(Just b) | False = Nothing

c :: Bool
(Just c) | False = Nothing
         | True = Just True
