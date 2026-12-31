
{- cabal setup file -}

import Prelude
import Distribution.Simple
import qualified Build.Configure as Configure

main :: IO ()
main = defaultMainWithHooks simpleUserHooks
        { preConf = \_ _ -> do
                Configure.run Configure.tests
                return (Nothing, [])    
        }
