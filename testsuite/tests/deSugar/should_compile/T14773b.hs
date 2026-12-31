module T14773b where

import Prelude

b :: Bool
(Just b) | False = Nothing

c :: Bool
(Just c) | False = Nothing
         | True = Just True
