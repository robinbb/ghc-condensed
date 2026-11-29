-- Test we don't get a cycle for "phantom" superclasses,
-- even if the phantomness is behind a type synonym
{-# LANGUAGE ConstraintKinds #-}
{-# LANGUAGE AllowAmbiguousTypes #-}
    -- 'meth' is ambiguous

module TcOK where

import Data.Int (Int)

class A ctxt c where
    meth :: ctxt => c -> c

type Bish = B Int

class A Bish c => B c where
