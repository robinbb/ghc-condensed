import Prelude; import qualified Data.List.NonEmpty as NE
f xs = maybe (error "head: empty list") NE.head (NE.nonEmpty xs)

g xs = f xs

main = g []
