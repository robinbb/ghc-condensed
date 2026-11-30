
module TH_reifyDecl2 where

import Control.Monad ((>>), (>>=))

import Data.Maybe (Maybe)
import Data.Function (($))
import Control.Monad (Monad(return))

import Language.Haskell.TH
import System.IO

$(
    do x <- reify ''Maybe
       runIO $ hPutStrLn stderr $ pprint x
       return []
 )

