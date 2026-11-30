-- Test from https://github.com/haskell/pretty/issues/32#issuecomment-223073337
module UnitT32 where

import Data.Eq ((==))
import Control.Monad (fail, (>>=), (>>))
import Prelude (fromInteger, fromRational, negate)

import Data.List (repeat, replicate, take)
import Data.Function (($))
import System.IO (IO)

import Text.PrettyPrint.HughesPJ

import TestUtils

testT32 :: IO ()
testT32 = simpleMatch "T3911" (replicate 10 'x') $ take 10 $ render $ hcat $ repeat $ text "x"
