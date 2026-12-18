<script setup>
import { ref, onMounted, computed } from 'vue'

const productos = ref([])
const cargando = ref(true)
const error = ref(null)
const busqueda = ref('')

const nuevoNombre = ref('')
const nuevoPrecio = ref(0)
const nuevoStock = ref(0)
const guardando = ref(false)

const obtenerProductos = async () => {
  cargando.value = true
  error.value = null
  try {
    const respuesta = await fetch('/api/productos')
    if (!respuesta.ok) throw new Error(`Error HTTP: ${respuesta.status}`)
    const datos = await respuesta.json()
    productos.value = Array.isArray(datos) ? datos : []
  } catch (err) {
    error.value = err.message || 'Error de conexión con la API REST'
  } finally {
    cargando.value = false
  }
}

const agregarProducto = async () => {
  if (!nuevoNombre.value || nuevoPrecio.value <= 0) return
  guardando.value = true
  try {
    const res = await fetch('/api/productos', {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({
        nombre: nuevoNombre.value,
        precio: parseFloat(nuevoPrecio.value),
        stock: parseInt(nuevoStock.value)
      })
    })
    if (res.ok) {
      nuevoNombre.value = ''
      nuevoPrecio.value = 0
      nuevoStock.value = 0
      await obtenerProductos()
    }
  } catch (err) {
    alert('Error al guardar el producto')
  } finally {
    guardando.value = false
  }
}

const eliminarProducto = async (id, nombre) => {
  if (!confirm(`¿Eliminar "${nombre}"?`)) return
  try {
    await fetch(`/api/productos?id=${id}`, { method: 'DELETE' })
    await obtenerProductos()
  } catch (err) {
    alert('Error al eliminar producto')
  }
}

const productosFiltrados = computed(() => {
  if (!busqueda.value.trim()) return productos.value
  const q = busqueda.value.toLowerCase()
  return productos.value.filter(p => 
    p.nombre.toLowerCase().includes(q) || p.id.toString().includes(q)
  )
})

onMounted(() => {
  obtenerProductos()
})
</script>

<template>
  <div class="container my-5">
    <div class="d-flex justify-content-between align-items-center mb-4">
      <div>
        <h1 class="h2 text-primary fw-bold mb-1">
          <i class="bi bi-box-seam me-2"></i>Catálogo de Productos
        </h1>
        <p class="text-muted mb-0">Vue 3 SPA + Vite + PHP REST API + Docker Multi-Stage</p>
      </div>
      <button @click="obtenerProductos" class="btn btn-outline-primary rounded-pill px-3" :disabled="cargando">
        <i class="bi bi-arrow-clockwise me-1" :class="{ 'spin': cargando }"></i> Recargar
      </button>
    </div>

    <!-- Buscador y Formulario -->
    <div class="card card-body shadow-sm border-0 mb-4 rounded-3">
      <h5 class="card-title text-secondary mb-3"><i class="bi bi-plus-circle me-1"></i> Añadir Nuevo Producto</h5>
      <form @submit.prevent="agregarProducto" class="row g-3">
        <div class="col-md-5">
          <input v-model="nuevoNombre" type="text" class="form-control" placeholder="Nombre del producto" required>
        </div>
        <div class="col-md-3">
          <input v-model="nuevoPrecio" type="number" step="0.01" class="form-control" placeholder="Precio (€)" required>
        </div>
        <div class="col-md-2">
          <input v-model="nuevoStock" type="number" class="form-control" placeholder="Stock" required>
        </div>
        <div class="col-md-2">
          <button type="submit" class="btn btn-primary w-100 fw-bold" :disabled="guardando">
            <span v-if="guardando" class="spinner-border spinner-border-sm me-1"></span>
            Guardar
          </button>
        </div>
      </form>
    </div>

    <div class="mb-4">
      <input v-model="busqueda" type="text" class="form-control shadow-sm" placeholder="Buscar producto por nombre o ID...">
    </div>

    <!-- Spinner / Alerta / Tabla -->
    <div v-if="cargando" class="text-center py-5">
      <div class="spinner-border text-primary mb-2" role="status"></div>
      <p class="text-muted">Cargando productos desde la API...</p>
    </div>

    <div v-else-if="error" class="alert alert-danger shadow-sm" role="alert">
      <i class="bi bi-exclamation-triangle-fill me-2"></i>{{ error }}
    </div>

    <div v-else-if="productosFiltrados.length > 0" class="card shadow-sm border-0 rounded-3 overflow-hidden">
      <div class="table-responsive">
        <table class="table table-hover align-middle mb-0">
          <thead class="table-dark">
            <tr>
              <th scope="col" class="ps-4">ID</th>
              <th scope="col">Nombre</th>
              <th scope="col" class="text-end">Precio (€)</th>
              <th scope="col" class="text-center">Stock</th>
              <th scope="col" class="text-center">Acciones</th>
            </tr>
          </thead>
          <tbody>
            <tr v-for="p in productosFiltrados" :key="p.id">
              <td class="ps-4 fw-bold">#{{ p.id }}</td>
              <td>{{ p.nombre }}</td>
              <td class="text-end fw-bold text-primary">{{ Number(p.precio).toFixed(2) }} €</td>
              <td class="text-center">{{ p.stock }} unid.</td>
              <td class="text-center">
                <button @click="eliminarProducto(p.id, p.nombre)" class="btn btn-outline-danger btn-sm rounded-pill">
                  <i class="bi bi-trash"></i> Borrar
                </button>
              </td>
            </tr>
          </tbody>
        </table>
      </div>
    </div>

    <div v-else class="text-center py-5 card border-0 shadow-sm rounded-3">
      <p class="text-muted mb-0">No se encontraron productos.</p>
    </div>
  </div>
</template>

<style scoped>
.spin { animation: spin 1s linear infinite; }
@keyframes spin { 100% { transform: rotate(360deg); } }
</style>
