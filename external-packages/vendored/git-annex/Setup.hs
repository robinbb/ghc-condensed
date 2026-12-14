
{- cabal setup file -}

import Control.Monad ((>>))
import Data.Maybe (Maybe(Nothing))
import Control.Monad (return)
import System.IO (IO)
import Distribution.Simple
import qualified Build.Configure as Configure

main :: IO ()
main = defaultMainWithHooks simpleUserHooks
        { preConf = \_ _ -> do
                Configure.run Configure.tests
                return (Nothing, [])    
        }
