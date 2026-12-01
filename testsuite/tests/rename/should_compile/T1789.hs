{-# OPTIONS_GHC -fwarn-missing-import-lists #-}

-- Test #1789
module T1789 where

import Prelude
import Data.Map
import Data.Set (Set)
import Data.List.NonEmpty (NonEmpty(..))
import Data.Maybe hiding (isJust)
import qualified Data.Set as Set

-- an unused import is an error, and GHC credits a name to a whole import of
-- any module before a listed one, so each listed import names what no whole
-- import above provides, and every import has a use
_a = id
_b = empty
_c :: Set () -> ()
_c _ = ()
_d = (:|)
_e = fromMaybe
_f = Set.empty
