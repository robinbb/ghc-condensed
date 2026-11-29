module OpaqueParseFail2 where

import Prelude  -- prelude-imports: no dump; list the names by hand

f = id
{-# OPAQUE SPECIALISE f :: Int -> Int #-}
