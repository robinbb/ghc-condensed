{-# LANGUAGE TypeApplications #-}
{-# LANGUAGE MonoLocalBinds #-}
{-# LANGUAGE UndecidableSuperClasses #-}

module T20043 where
import Prelude  -- prelude-imports: no dump; list the names by hand
import Data.Kind
data T1
data T2

type All :: Type -> Type -> Constraint
class All T1 xs => All c xs
repo :: forall (a :: Type). All T2 a => a -> a
repo x =
    let _y = undefined @a
    in x
