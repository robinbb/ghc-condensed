{-# LANGUAGE PatternSynonyms #-}
module RecompCompletePragmaA where

import Prelude  -- prelude-imports: no dump; list the names by hand

data T = MkT Int | MkU Bool

-- Record pattern synonyms, so a record update goes through them
pattern P :: Int -> T
pattern P{pf} = MkT pf

pattern Q :: Bool -> T
pattern Q{qf} = MkU qf

pattern Z :: String
pattern Z = ""

{-# COMPLETE P, Q #-}
{-# COMPLETE Z #-}
