import { connect } from '@mywallpaper/sdk'
import definition from '../addon.ts'

const mw = await connect(definition)
mw.ready()
