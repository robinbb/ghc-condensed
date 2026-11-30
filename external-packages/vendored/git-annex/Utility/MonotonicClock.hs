{- Monotonic clocks
 -
 - Copyright 2024 Joey Hess <id@joeyh.name>
 -
 - License: BSD-2-clause
 -}

{-# LANGUAGE GeneralizedNewtypeDeriving #-}
{-# LANGUAGE CPP #-}

module Utility.MonotonicClock where

import Data.Eq ((==))
import Control.Monad (fail, (>>))
import Prelude (fromInteger, fromRational, negate)

import Data.Either (either)
import Data.Function (const, ($), (.))
import Data.Functor ((<$>))
import Control.Monad (Monad(return, (>>=)))
import Data.Eq (Eq)
import Data.Ord (Ord)
import Text.Show (Show)
import System.IO (IO)
import Prelude (Integer, Num, fromIntegral)

import qualified System.Clock as Clock
#ifdef linux_HOST_OS
import Utility.Exception
#endif

newtype MonotonicTimestamp = MonotonicTimestamp Integer
	deriving (Show, Eq, Ord, Num)

-- On linux, this uses a clock that advances while the system is suspended,
-- except for on very old kernels (eg 2.6.32).
-- On other systems, that is not available, and the monotonic clock will
-- not advance while suspended.
currentMonotonicTimestamp :: IO MonotonicTimestamp
currentMonotonicTimestamp =
	(MonotonicTimestamp . fromIntegral . Clock.sec) <$>
#ifdef linux_HOST_OS
		(tryNonAsync (Clock.getTime Clock.Boottime)
			>>= either (const $ Clock.getTime Clock.Monotonic) return)
#else
		Clock.getTime Clock.Monotonic
#endif
