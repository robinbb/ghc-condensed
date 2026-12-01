module T10182 where
import Text.Show (Show(show))
import T10182a ()
instance Show (a -> b) where
    show _  = ""
