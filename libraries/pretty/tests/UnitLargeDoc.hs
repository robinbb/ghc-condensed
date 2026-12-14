module UnitLargeDoc where

import Control.Monad ((>>=), (>>))
import Prelude (fromInteger)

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
  _ <- evaluate largeDocRender
  return ()

largeDocRender :: String
largeDocRender = force $ render $ vcat $ replicate 10000000 $ text "Hello"

