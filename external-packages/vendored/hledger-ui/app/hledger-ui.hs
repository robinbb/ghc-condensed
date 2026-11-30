import Data.Eq ((==))
import Control.Monad (fail, (>>=), (>>))
import Prelude (fromInteger, fromRational, negate)
import System.IO (IO)
import Hledger.UI.Main (hledgerUiMain)

main :: IO ()
main = hledgerUiMain
