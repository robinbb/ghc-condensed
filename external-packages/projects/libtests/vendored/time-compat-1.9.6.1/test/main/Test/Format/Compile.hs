-- Tests succeed if module compiles
{-# LANGUAGE GeneralizedNewtypeDeriving #-}

module Test.Format.Compile
    (
    ) where

import Prelude  -- prelude-imports: no dump; list the names by hand

-- Doesn't work with old time
-- 
-- import Data.Time.Compat
-- 
-- newtype WrappedUTCTime =
--     MkWrappedUTCTime UTCTime
--     deriving (FormatTime, ParseTime)
-- 
-- newtype Wrapped t =
--     MkWrapped t
--     deriving (FormatTime, ParseTime)
