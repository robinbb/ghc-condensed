-- this should be fast
module Main (main) where

import Data.Eq ((==))
import Control.Monad (fail, (>>=), (>>))
import Prelude (fromInteger, fromRational, negate)

import Data.List (concat, replicate)
import Data.Either (either)
import Data.Function (const, ($))
import Data.Ord (Ord((<)))
import Data.String (String)
import Text.Show (Show(show))
import System.IO (IO, putStrLn)
import Prelude (Integral(div), Num((-)), seq)

import Control.DeepSeq (NFData (..))
import System.CPUTime (getCPUTime)
import Text.Printf (printf)
import Test.Tasty (defaultMain)
import Test.Tasty.HUnit (testCaseSteps, assertBool)

import Text.Parsec
import Text.Parsec.String (Parser)

main :: IO ()
main = defaultMain $ testCaseSteps "issue-171" $ \info -> do
  time0 <- getCPUTime
  check $ concat $ replicate 100000 "a "
  time1 <- getCPUTime
  let diff = (time1 - time0) `div` 1000000000
  info $ printf "%d milliseconds\n" diff
  assertBool "" (diff < 200)

parser :: Parser [String]
parser = many (char 'a' <|> char 'b') `sepBy` char ' '

check :: String -> IO ()
check s = putStrLn $ either onError (const "") $ parse parser {- important: pass input as SourceName -} s s

onError :: ParseError -> String
onError err = rnf (show err) `seq` "error"
