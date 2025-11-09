import { FormEvent, useState } from 'react';
import { useNavigate } from 'react-router-dom';

import Button from '@/components/common/Button';
import Input from '@/components/common/Input';
import { useAppDispatch, useAppSelector } from '@/store';
import { createAssignment } from '@/store/slices/assignmentSlice';

function CreateAssignment() {
  const navigate = useNavigate();
  const dispatch = useAppDispatch();
  const { loading, error } = useAppSelector((state) => state.assignment);

  const [formData, setFormData] = useState({
    classroom_id: '',
    title: '',
    description: '',
    due_date: '',
    total_points: 100,
    status: 'draft' as 'draft' | 'published' | 'closed',
  });

  const handleSubmit = async (e: FormEvent) => {
    e.preventDefault();
    try {
      const result = await dispatch(createAssignment(formData)).unwrap();
      navigate(`/assignments/${result.id}`);
    } catch (err) {
      console.error('Failed to create assignment:', err);
    }
  };

  return (
    <div className="mx-auto max-w-2xl">
      <div className="mb-6">
        <button
          onClick={() => navigate('/assignments')}
          className="text-gray-400 hover:text-gray-600"
        >
          <svg
            className="h-6 w-6"
            fill="none"
            viewBox="0 0 24 24"
            stroke="currentColor"
          >
            <path
              strokeLinecap="round"
              strokeLinejoin="round"
              strokeWidth={2}
              d="M15 19l-7-7 7-7"
            />
          </svg>
        </button>
        <h1 className="mt-2 text-3xl font-bold text-gray-900">Create Assignment</h1>
      </div>

      <div className="rounded-lg bg-white p-8 shadow">
        {error && (
          <div className="mb-6 rounded-md bg-red-50 p-4">
            <p className="text-sm text-red-800">{error}</p>
          </div>
        )}

        <form onSubmit={handleSubmit} className="space-y-6">
          <Input
            label="Title"
            name="title"
            required
            value={formData.title}
            onChange={(e) => setFormData({ ...formData, title: e.target.value })}
            placeholder="Assignment title"
          />

          <div>
            <label
              htmlFor="description"
              className="mb-1 block text-sm font-medium text-gray-700"
            >
              Description
            </label>
            <textarea
              id="description"
              name="description"
              rows={4}
              required
              value={formData.description}
              onChange={(e) =>
                setFormData({ ...formData, description: e.target.value })
              }
              className="w-full rounded-lg border border-gray-300 px-4 py-2"
              placeholder="Assignment description"
            />
          </div>

          <Input
            label="Due Date"
            name="due_date"
            type="datetime-local"
            required
            value={formData.due_date}
            onChange={(e) => setFormData({ ...formData, due_date: e.target.value })}
          />

          <Input
            label="Total Points"
            name="total_points"
            type="number"
            required
            value={formData.total_points}
            onChange={(e) =>
              setFormData({ ...formData, total_points: parseInt(e.target.value) })
            }
          />

          <div className="flex justify-end space-x-3 border-t pt-6">
            <Button
              type="button"
              variant="outline"
              onClick={() => navigate('/assignments')}
            >
              Cancel
            </Button>
            <Button type="submit" variant="primary" isLoading={loading}>
              Create Assignment
            </Button>
          </div>
        </form>
      </div>
    </div>
  );
}

export default CreateAssignment;
