{-# LANGUAGE TypeFamilyDependencies #-}

-- The overlapped equations of T6018's Foo and Bar, which that test kept as
-- a regression test for the injectivity check: an equation that earlier
-- ones overlap is an error here, and the injectivity check must not report
-- the families before that, so the two errors below are the whole output.
module T6018inacc where

import Prelude (fromInteger)

import Data.Bool (Bool(True))
import Data.Char (Char)
import Data.Int (Int)

-- The last equation contains a concrete type. Since it is overlapped it is
-- dropped from the injectivity check and reported.
type family Foo a = r | r -> a where
    Foo Int  = Bool
    Foo Bool = Int
    Foo Bool = Bool

-- this one was tricky in the early implementation of injectivity.  Now it is
-- identical to the above but we still keep it as a regression test.
type family Bar a = r | r -> a where
    Bar Int  = Bool
    Bar Bool = Int
    Bar Bool = Char

foo :: Foo a -> Foo a
foo x = x

fooapp1 :: Bool
fooapp1 = foo True

bar :: Bar a -> Bar a
bar x = x

barapp1 :: Bool
barapp1 = bar True

barapp2 :: Int
barapp2 = bar 1
