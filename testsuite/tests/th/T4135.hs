{-# LANGUAGE TypeFamilies,TemplateHaskell #-}
module Bug where

import Control.Monad ((>>), (>>=))

import Data.Maybe (Maybe)
import Data.Char (Char)
import Data.Function (($))
import Control.Monad (Monad(return))

import Language.Haskell.TH
import System.IO

class C a where
    type T a

$(do { ds <- [d|
                 instance C (Maybe a) where
                    type T (Maybe a) = Char
             |]
     ; runIO $ do { putStrLn (pprint ds); hFlush stdout }
     ; return ds })

