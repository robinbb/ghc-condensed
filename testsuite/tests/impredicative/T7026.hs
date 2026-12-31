module Bug where

    import Prelude
    import GHC.Stack (HasCallStack)

    f1 :: Maybe (HasCallStack => Char)
    f1 = Just 'C'
