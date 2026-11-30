{-# LANGUAGE TemplateHaskell #-}
{-# LANGUAGE TypeFamilies #-}
module T17688b where

import Control.Monad ((>>), (>>=))

import Data.Function (($))
import Control.Monad (Monad(return))
import Prelude (type (~))

import Data.Kind
import Language.Haskell.TH hiding (Type)
import System.IO

$(do decs <- [d| type T :: forall (a :: Type) -> (a ~ a) => Type
                 data T x |]
     runIO $ hPutStrLn stderr $ pprint decs
     return [] )
