import Control.Monad ((>>=))
import Data.Eq (Eq((==)))
import System.IO (IO, getContents)
import Data.List (group)
import System.Exit (exitFailure, exitSuccess)
import qualified Data.List.NonEmpty as NE
import Prelude (maybe, error)

main :: IO ()
main = do
  _ <- getContents
  if maybe (error "last: empty list") NE.last (NE.nonEmpty (group "a")) == "a" then exitSuccess else exitFailure

