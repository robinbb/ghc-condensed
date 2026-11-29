module T22840A where

import Data.Maybe (Maybe(Just, Nothing))
import Data.Bool (Bool)
import Data.String (String)

data T = MkT !(Maybe Bool)

disp :: T -> String
disp (MkT b) =
  case b of
    Nothing -> "Nothing"
    Just _ -> "Just"
