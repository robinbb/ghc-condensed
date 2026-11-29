-- test splicing of a generated data declarations

module TH_spliceDecl1
where

import Data.Maybe (Maybe(Nothing))
import Control.Monad (Monad(return))

import Language.Haskell.TH


-- splice a simple data declaration
$(return [DataD [] (mkName "T") [] Nothing [NormalC (mkName "C") []] []])
