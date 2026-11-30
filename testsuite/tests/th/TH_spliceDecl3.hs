-- test splicing of reified and renamed data declarations

module TH_spliceDecl3
where

import Control.Monad (fail, (>>=))

import Language.Haskell.TH
import TH_spliceDecl3_Lib

data T = C

$(do { TyConI d <- reify ''T; rename' d})
