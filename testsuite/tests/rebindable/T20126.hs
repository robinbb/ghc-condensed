
module Foo where

import Prelude hiding (ifThenElse)

class Wombat a

ifThenElse :: Wombat a => Bool -> a -> a -> a
ifThenElse _ ok _ = ok

foo :: ()
foo = if True then () else ()
