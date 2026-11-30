--We check the generation count as a way to verify an RTS argument
--was actually parsed and accepted by the RTS.

import Control.Monad ((>>=))
import Data.Function (($), (.))
import Text.Show (Show(show))
import System.IO (IO, putStr)
import GHC.RTS.Flags (getGCFlags, generations)

main :: IO ()
main = do
    gcFlags <- getGCFlags
    putStr . show $ generations gcFlags
