import Prelude (fromInteger)
import System.IO (IO)
import GHC.Conc

main :: IO ()
main = setNumCapabilities 100000
