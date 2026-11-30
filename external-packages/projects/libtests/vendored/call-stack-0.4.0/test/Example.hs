{-# LANGUAGE CPP #-}

#if __GLASGOW_HASKELL__ >= 704
{-# LANGUAGE ConstraintKinds #-}
#define HasCallStack_ HasCallStack =>
#else
#define HasCallStack_
#endif

module Example where

import Prelude  -- prelude-imports: no dump; list the names by hand

import           Data.CallStack

test :: CallStack
test = foo

foo :: HasCallStack_ CallStack
foo = bar

bar :: HasCallStack_ CallStack
bar = callStack
