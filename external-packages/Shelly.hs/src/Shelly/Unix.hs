{-# LANGUAGE OverloadedStrings #-}

-- | Commands that only work on Unix.
module Shelly.Unix
  ( kill
  ) where

import Data.String (fromString)

import Prelude

import Shelly
import qualified Data.Text as T

kill :: Int -> Sh ()
kill pid = run_ "kill" ["-15", T.pack $ show pid]
