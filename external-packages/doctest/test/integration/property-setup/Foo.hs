module Foo where

import Prelude (
                undefined)

-- $setup
-- >>> import Test.QuickCheck
-- >>> let arbitraryEven = (* 2) `fmap` arbitrary

-- |
-- prop> forAll arbitraryEven even
foo = undefined
