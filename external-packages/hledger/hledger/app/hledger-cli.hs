-- the hledger command-line executable; see Hledger/Cli.hs

module Main (main)
where
import Data.Eq ((==))
import Control.Monad (fail, (>>=), (>>))
import Prelude (fromInteger, fromRational, negate)
import System.IO (IO)
import Hledger.Cli qualified (main)

-- Have to write this explicitly for GHC 9.0.1a for some reason:
main :: IO ()
main = Hledger.Cli.main
