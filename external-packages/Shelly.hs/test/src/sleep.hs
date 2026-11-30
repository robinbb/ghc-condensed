import Data.Eq ((==))
import Control.Monad (fail, (>>=), (>>))
import Data.String (fromString)
import Prelude (fromInteger, fromRational, negate)
import Data.Function (($))
import System.IO (IO)
{-# Language OverloadedStrings #-}
import Shelly

main :: IO ()
main =
  shelly $ do
    echo "sleeping"
    run "sleep" ["5"]
    echo "all done"
