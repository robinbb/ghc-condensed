
import Data.Eq ((==))
import Control.Monad (fail, (>>=), (>>))
import Prelude (fromInteger, fromRational, negate)
import Data.Function (($))
import System.IO (IO)
import Test.Tasty

import Bugs ( bugs )
import Features ( features )

main :: IO ()
main = do
  defaultMain $ testGroup "All"
    [ testGroup "Bugs" bugs
    , testGroup "Features" features
    ]
