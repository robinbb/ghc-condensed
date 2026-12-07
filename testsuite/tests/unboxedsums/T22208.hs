{-# LANGUAGE MagicHash                 #-}
{-# LANGUAGE UnboxedSums               #-}
{-# LANGUAGE UnboxedTuples             #-}
module M where

import GHC.Base

-- Reproducer from #22208
foo :: (# Float# | Double# #) -> (# Float# | Float #)
foo (# x | #) = (# x | #)
foo _ = error "foo: unexpected argument"
bar :: (# Word# | Int64# #) -> (# Double# | Word# #)
bar (# y | #) = let x = y in (# | x #)
bar _ = error "bar: unexpected argument"
baz :: (# Word# | Word64# #) -> (# Word# | (##) #)
baz (# x | #) = (# x | #)
baz _ = error "baz: unexpected argument"

foo1 :: (# Float# | Double# #) -> (# Float# | Float #)
foo1 (# x | #) = (# x | #)
foo1 _ = error "foo1: unexpected argument"
bar1 :: (# Word# | Int64# #) -> (# Double# | Word# #)
bar1 (# y | #) = let x = y in (# | x #)
bar1 _ = error "bar1: unexpected argument"
baz1 :: (# Word# | Word64# #) -> (# Word# | (##) #)
baz1 (# x | #) = (# x | #)
baz1 _ = error "baz1: unexpected argument"

-- i8 value from w64 slot
baz2 :: (# Int8# | Word64# #) -> (# Int8# | (##) #)
baz2 (# x | #) = (# x | #)
baz2 _ = error "baz2: unexpected argument"

-- w8 value from w64 slot
baz3 :: (# Word8# | Word64# #) -> (# Word8# | (##) #)
baz3 (# x | #) = (# x | #)
baz3 _ = error "baz3: unexpected argument"

-- w8 from w slot
baz4 :: (# Word8# | Word# #) -> (# Word8# | (##) #)
baz4 (# x | #) = (# x | #)
baz4 _ = error "baz4: unexpected argument"

-- w from w slot
baz5 :: (# Word8# | Word# #) -> (# Word# | (##) #)
baz5 (# | x #) = (# x | #)
baz5 _ = error "baz5: unexpected argument"

-- addr from w slot
baz6 :: (# Addr# | Word# #) -> (# Addr# | (##) #)
baz6 (# x | #) = (# x | #)
baz6 _ = error "baz6: unexpected argument"
