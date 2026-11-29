{-# LANGUAGE PatternSynonyms #-}

module T11633 where

import Data.Int (Int)
import Data.String (String)

data ARecord = ARecord {anInt :: Int, aString :: String}

-- This works...
pattern AGoodPat :: Int -> String -> ARecord
pattern AGoodPat n s = ARecord {anInt=n, aString=s}

pattern ABadPat :: Int -> String -> ARecord
pattern ABadPat n s = ARecord {aString=s, anInt=n}
