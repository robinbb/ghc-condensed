module Bug where

    import Data.Maybe (Maybe(Just))
    import Data.Char (Char)
    import GHC.Stack (HasCallStack)

    f1 :: Maybe (HasCallStack => Char)
    f1 = Just 'C'
