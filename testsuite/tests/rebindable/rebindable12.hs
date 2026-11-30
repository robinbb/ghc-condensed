module Rebindable12 where

import Prelude hiding (ifThenElse)  -- the module defines its own
ifThenElse :: Char -> () -> () -> () -> ()
ifThenElse _ _ _ _ = ()

y :: ()
y = if 'a' then () else ()
