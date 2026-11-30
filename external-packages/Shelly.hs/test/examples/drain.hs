import Data.Eq ((==))
import Control.Monad (fail, (>>=), (>>))
import Data.String (fromString)
import Prelude (fromInteger, fromRational, negate)
import Data.Function (($))
import System.IO (IO)
{-# Language OverloadedStrings, ExtendedDefaultRules #-}

import Shelly
import Control.Monad (void)
import Data.Text (Text)

default (Text)

main :: IO ()
main = do
  let exDir = "./test/examples"
  void $ shelly $ do
    let strs = ["a", "b"] :: [String]
    let texts = ["a", "b"] :: [Text]
    let inferred = ["a", "b"]
    res <- cmd (exDir </> "drain.sh") strs texts inferred
    echo "haskell done"
    echo res
    cmd $ exDir </> "printer.sh"
