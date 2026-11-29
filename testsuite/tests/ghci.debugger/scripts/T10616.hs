
import Data.Bool (Bool(False, True))
import Data.Function (const)
data D a = A | B

f d@A = const True d
f B = False
