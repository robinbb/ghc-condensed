{-# LANGUAGE PatternSynonyms, ViewPatterns #-}
module RecompCompletePragmaA where

import Data.Bool (Bool)
import Data.Int (Int)
import Data.Maybe (Maybe(Just, Nothing))
import Data.String (String)

data T = MkT Int | MkU Bool

-- Record pattern synonyms, so a record update goes through them; P is
-- opaque, a view that can fail, so that a COMPLETE pragma naming it alone
-- is a claim the checker trusts
pattern P :: Int -> T
pattern P{pf} <- ((\case { MkT n -> Just n; _ -> Nothing }) -> Just pf) where
  P pf = MkT pf

pattern Q :: Bool -> T
pattern Q{qf} = MkU qf

pattern Z :: String
pattern Z = ""

{-# COMPLETE P #-}
{-# COMPLETE P, Q #-}
{-# COMPLETE Z #-}
