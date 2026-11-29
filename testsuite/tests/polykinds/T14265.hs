
module T124265 where

import Prelude  -- prelude-imports: no dump; list the names by hand

import Control.Monad.Trans.State( StateT )

f :: proxy _ -> ()
f _ = ()

foo :: StateT _ _ ()
foo = undefined
