/** @type {import('tailwindcss').Config} */
module.exports = {
  content: [
    "./app/views/**/*.{html,erb}",
    "./app/helpers/**/*.rb",
    "./app/javascript/**/*.js",
  ],
  theme: {
    extend: {
      colors: {
        crm: { bg: "#0f172a", card: "#1e293b", accent: "#facc15" },
      },
    },
  },
  plugins: [],
};
