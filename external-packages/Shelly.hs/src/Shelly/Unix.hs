{-# LANGUAGE OverloadedStrings #-}

-- | Commands that only work on Unix.
module Shelly.Unix
  ( kill
  ) where

import Data.String (fromString)

import Data.Function (($))
import Data.Int (Int)
import Text.Show (Show(show))

import Shelly
import qualified Data.Text as T

kill :: Int -> Sh ()
kill pid = run_ "kill" ["-15", T.pack $ show pid]
