{-# LANGUAGE TypeApplications #-}

module Main (main) where

import Data.Eq ((==))
import Control.Monad (fail, (>>=), (>>))
import Prelude (fromInteger, fromRational, negate)

import System.IO (IO)

import qualified Properties.OsString as PropOs
import qualified Properties.PosixString as PropPos
import qualified Properties.WindowsString as PropWin
import qualified Properties.ShortByteString as PropSBS
import qualified Properties.ShortByteString.Word16 as PropSBSW16
import TestUtil

main :: IO ()
main = runTests (PropSBS.tests ++ PropSBSW16.tests ++ PropWin.tests ++ PropPos.tests ++ PropOs.tests)
