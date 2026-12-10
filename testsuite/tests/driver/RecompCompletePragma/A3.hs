{-# LANGUAGE PatternSynonyms #-}
module RecompCompletePragmaA where

import Data.Bool (Bool)
import Data.Int (Int)
import Data.String (String)

data T = MkT Int | MkU Bool

-- Record pattern synonyms, so a record update goes through them
pattern P :: Int -> T
pattern P{pf} = MkT pf

pattern Q :: Bool -> T
pattern Q{qf} = MkU qf

pattern Z :: String
pattern Z = ""

{-# COMPLETE P #-}
{-# COMPLETE P, Q #-}
{-# COMPLETE Z #-}
