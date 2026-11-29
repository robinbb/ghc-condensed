
module M where

import Data.Bool (Bool(True))
import Control.Monad (Monad(return))
import System.IO (IO)

-- GHC's GHC.Parser.PostProcess had a piece of code like this

f :: IO ()
f
 | True = do
 let x = ()
     y = ()
 return ()
 | True = return ()

