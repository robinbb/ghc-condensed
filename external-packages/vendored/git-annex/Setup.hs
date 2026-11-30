{-# OPTIONS_GHC -fno-warn-tabs #-}

{- cabal setup file -}

import Data.Eq ((==))
import Control.Monad (fail, (>>=), (>>))
import Prelude (fromInteger, fromRational, negate)
import Data.Maybe (Maybe(Just, Nothing))
import Data.Function (($))
import Control.Monad (return, (=<<))
import System.IO (IO)
import Distribution.Simple
import qualified Build.Configure as Configure

main :: IO ()
main = defaultMainWithHooks simpleUserHooks
	{ preConf = \_ _ -> do
		Configure.run Configure.tests
		return (Nothing, [])	
	}
