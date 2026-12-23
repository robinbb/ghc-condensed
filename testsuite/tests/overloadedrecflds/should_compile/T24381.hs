-- #24381: a binder named like a field without a selector is no shadowing.
{-# LANGUAGE NoFieldSelectors #-}
module M where
data T = C { x :: () }
f x = x
