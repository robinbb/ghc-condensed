module UnitLargeDoc where

import Data.Eq ((==))
import Control.Monad (fail, (>>=), (>>))
import Prelude (fromInteger, fromRational, negate)

import Data.List (replicate)
import Data.Function (($))
import Control.Monad (Monad(return))
import Data.String (String)
import System.IO (IO, putStrLn)

import Text.PrettyPrint.HughesPJ

import Control.DeepSeq
import Control.Exception

testLargeDoc :: IO ()
testLargeDoc = do
  putStrLn "Testing large doc..."
  evaluate largeDocRender
  return ()

largeDocRender :: String
largeDocRender = force $ render $ vcat $ replicate 10000000 $ text "Hello"

