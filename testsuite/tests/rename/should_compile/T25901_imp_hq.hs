
module T25901_imp_hq where

import Data.Int (Int)

import qualified Data.Proxy as T hiding (data ..)
import qualified Data.Proxy as D hiding (type ..)

f :: T.Proxy Int
f = D.Proxy