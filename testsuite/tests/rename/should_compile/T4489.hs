{-# OPTIONS_GHC -fwarn-missing-import-lists #-}
module T4489 where

import Data.Maybe
import Data.Either( Either(..) )

-- an unused import is an error, and GHC credits a name to a whole import of
-- any module before a listed one, so the item form uses another module
_x = (isJust, Left)
