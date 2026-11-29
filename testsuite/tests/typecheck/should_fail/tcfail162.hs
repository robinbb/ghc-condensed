


-- Kind error message should not contain bangs

module ShouldFail where

import Prelude  -- prelude-imports: no dump; list the names by hand

import Foreign.ForeignPtr

data Foo = Foo {-# UNPACK #-} !(ForeignPtr)

 
